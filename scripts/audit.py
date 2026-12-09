#!/usr/bin/env python3
"""Audit standalone Lean 4 proof files in this repository.

Pure Python standard library; safe under `python -B -O`.

Checks performed on every `.lean` proof file under the configured proof root(s):
  1. Standalone isolation: ONLY `import Mathlib` (or `import Mathlib.*`); no local/cross-file imports.
  2. Zero `sorry` / `admit` / escape hatches (`sorry`, `sorryAx`, `admit`, `native_decide`,
     `axiom`, `unsafe`, `implemented_by`, `@[extern ...]`).
  3. Portability hygiene: no hardcoded local workstation paths (e.g. `C:/Users/`, `/Users/`, `/home/`).
  4. Required docstring sections: `Prior Art & Attribution` and `Scope & Non-Claims`
     (with non-empty content inside Lean doc comments).
  5. `lake build` succeeds with 0 errors and 0 warnings (`moreLeanArgs = ["-DwarningAsError=true"]`
     plus output warning scan).
  6. Exact kernel axiom check via `lake env lean`: every declaration in every audited module
     uses only a subset of `{Classical.choice, Quot.sound, propext}` and declares 0 axioms.

Usage:
  python -B -O scripts/audit.py                         # audit all proof files
  python -B -O scripts/audit.py path/to/Proof.lean ...  # audit specific file(s) or dir(s)
  python -B -O scripts/audit.py --skip-build            # static checks only (no Lean invoked)
  python -B -O scripts/audit.py --json                  # emit machine-readable JSON report
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import tomllib
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
STANDARD_AXIOMS = frozenset({"Classical.choice", "Quot.sound", "propext"})
SKIP_DIRS = frozenset({".lake", ".git", "__pycache__", "node_modules", "docs", "scripts"})

# Static forbidden syntax on comment-stripped Lean source.
FORBIDDEN_SYNTAX_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("sorry", re.compile(r"(?<![\w.'])sorry(?:Ax)?(?![\w'])")),
    ("admit", re.compile(r"(?<![\w.'])admit(?![\w'])")),
    ("native_decide", re.compile(r"(?<![\w.'])native_decide(?![\w'])")),
    (
        "axiom_decl",
        re.compile(
            r"^[ \t]*(?:(?:private|protected|noncomputable|unsafe)\s+)*axiom\b",
            re.MULTILINE,
        ),
    ),
    (
        "unsafe_decl",
        re.compile(
            r"^[ \t]*(?:(?:private|protected|noncomputable)\s+)*unsafe\b",
            re.MULTILINE,
        ),
    ),
    ("implemented_by", re.compile(r"(?<![\w.'])implemented_by(?![\w'])")),
    ("extern_attr", re.compile(r"@\[[^\]]*\bextern\b")),
)

# Portability hygiene patterns scanned across the `.lean` file (no workstation-specific paths).
HYGIENE_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("local_windows_path", re.compile(r"\b[A-Za-z]:[/\\](?:Users|Documents)[/\\]", re.IGNORECASE)),
    ("local_posix_home_path", re.compile(r"(?:^|[\s`\"'(])/(?:Users|home)/[A-Za-z0-9._-]+/")),
)

CODE_HYGIENE_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = ()

IMPORT_LINE_RE = re.compile(
    r"^[ \t]*(?:(?:private|public|meta)\s+)*import\s+(.+?)[ \t]*$",
    re.MULTILINE,
)

REQUIRED_DOC_SECTIONS: tuple[tuple[str, re.Pattern[str]], ...] = (
    (
        "Prior Art & Attribution",
        re.compile(r"Prior\s+Art\s*(?:&|and)\s*Attribution\b", re.IGNORECASE),
    ),
    (
        "Scope & Non-Claims",
        re.compile(r"Scope\s*(?:&|and)\s*Non-Claims\b", re.IGNORECASE),
    ),
)

WARNING_LINE_RE = re.compile(r"(?:^|\s)warning:", re.IGNORECASE | re.MULTILINE)


def strip_lean_comments(text: str) -> str:
    """Strip Lean line (`--`) and nested block (`/- ... -/`) comments, preserving newlines."""
    out: list[str] = []
    i = 0
    n = len(text)
    block_depth = 0
    in_string = False

    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""

        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                out.append("  ")
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                out.append("  ")
                i += 2
            elif ch == "\n":
                out.append("\n")
                i += 1
            else:
                out.append(" ")
                i += 1
            continue

        if in_string:
            out.append(ch)
            if ch == "\\" and i + 1 < n:
                out.append(nxt)
                i += 2
            elif ch == '"':
                in_string = False
                i += 1
            else:
                i += 1
            continue

        if ch == '"':
            in_string = True
            out.append(ch)
            i += 1
        elif ch == "/" and nxt == "-":
            block_depth = 1
            out.append("  ")
            i += 2
        elif ch == "-" and nxt == "-":
            # Line comment: consume to newline
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
        else:
            out.append(ch)
            i += 1

    return "".join(out)


def extract_doc_comments(text: str) -> list[str]:
    """Extract all Lean doc comments (`/-! ... -/` and `/-- ... -/`), handling nesting."""
    docs: list[str] = []
    i = 0
    n = len(text)
    in_string = False

    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        nxt2 = text[i + 2] if i + 2 < n else ""

        if in_string:
            if ch == "\\" and i + 1 < n:
                i += 2
            elif ch == '"':
                in_string = False
                i += 1
            else:
                i += 1
            continue

        if ch == '"':
            in_string = True
            i += 1
        elif ch == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                i += 1
        elif ch == "/" and nxt == "-":
            is_doc = nxt2 in ("!", "-")
            start = i + 3 if is_doc else i + 2
            depth = 1
            i += 2
            while i < n and depth > 0:
                if text[i] == "/" and i + 1 < n and text[i + 1] == "-":
                    depth += 1
                    i += 2
                elif text[i] == "-" and i + 1 < n and text[i + 1] == "/":
                    depth -= 1
                    if depth == 0:
                        if is_doc:
                            docs.append(text[start:i])
                        i += 2
                        break
                    i += 2
                else:
                    i += 1
        else:
            i += 1

    return docs


def line_number_at(text: str, offset: int) -> int:
    return text.count("\n", 0, offset) + 1


def load_lake_libraries(repo: Path) -> list[dict]:
    lakefile = repo / "lakefile.toml"
    if not lakefile.is_file():
        return []
    data = tomllib.loads(lakefile.read_text(encoding="utf-8"))
    return list(data.get("lean_lib", []))


def configured_proof_roots(repo: Path) -> list[tuple[Path, Path]]:
    """Return list of `(src_dir, root_dir)` pairs for every configured `lean_lib`."""
    roots: list[tuple[Path, Path]] = []
    libs = load_lake_libraries(repo)
    for lib in libs:
        src_dir = (repo / lib.get("srcDir", ".")).resolve()
        globs = lib.get("globs") or lib.get("roots") or [lib["name"]]
        for g in globs:
            base = g[:-2] if g.endswith((".+", ".*")) else g
            root_dir = (src_dir / Path(*base.split("."))).resolve()
            roots.append((src_dir, root_dir))
    if not roots:
        default_root = (repo / "StandaloneProofs").resolve()
        roots.append((repo.resolve(), default_root))
    return roots


def file_to_module(path: Path, repo: Path, roots: list[tuple[Path, Path]]) -> str | None:
    resolved = path.resolve()
    for src_dir, root_dir in roots:
        try:
            resolved.relative_to(root_dir)
        except ValueError:
            continue
        rel = resolved.relative_to(src_dir).with_suffix("")
        return ".".join(rel.parts)
    # Fallback: relative to repo root
    try:
        rel = resolved.relative_to(repo.resolve()).with_suffix("")
        return ".".join(rel.parts)
    except ValueError:
        return None


def discover_proof_files(repo: Path, targets: list[str], roots: list[tuple[Path, Path]]) -> tuple[list[Path], list[str]]:
    """Discover `.lean` files to audit and report any stray `.lean` files outside roots."""
    files: list[Path] = []
    stray: list[str] = []

    if targets:
        for t in targets:
            p = Path(t)
            if not p.is_absolute():
                p = (repo / p).resolve()
            if p.is_file() and p.suffix == ".lean":
                files.append(p)
            elif p.is_dir():
                for f in sorted(p.rglob("*.lean")):
                    if not (SKIP_DIRS & set(f.parts)):
                        files.append(f.resolve())
            else:
                stray.append(f"Target not found or not a .lean file: {t}")
        return sorted(set(files)), stray

    seen: set[Path] = set()
    for _, root_dir in roots:
        if root_dir.is_dir():
            for f in sorted(root_dir.rglob("*.lean")):
                if not (SKIP_DIRS & set(f.parts)):
                    rf = f.resolve()
                    if rf not in seen:
                        seen.add(rf)
                        files.append(rf)

    # Also detect stray .lean files anywhere else in repo (excluding SKIP_DIRS)
    for folder, dirnames, filenames in os.walk(repo):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fname in filenames:
            if fname.endswith(".lean"):
                fp = (Path(folder) / fname).resolve()
                if fp not in seen:
                    rel = fp.relative_to(repo.resolve()).as_posix()
                    stray.append(f"Stray .lean file outside configured proof roots: {rel}")

    return sorted(files), stray


def display_path(path: Path, repo: Path) -> str:
    resolved = path.resolve()
    try:
        return resolved.relative_to(repo.resolve()).as_posix()
    except ValueError:
        return resolved.as_posix()


def check_static_file(path: Path, repo: Path) -> list[dict]:
    """Run all static checks (imports, sorry/admit, hygiene, docstrings) on one `.lean` file."""
    violations: list[dict] = []
    rel = display_path(path, repo)
    raw = path.read_text(encoding="utf-8")
    code = strip_lean_comments(raw)

    # 1. Standalone isolation: ONLY `import Mathlib` (or `import Mathlib.*`)
    imports: list[tuple[int, str]] = []
    for m in IMPORT_LINE_RE.finditer(code):
        ln = line_number_at(code, m.start())
        mod = m.group(1).strip()
        imports.append((ln, mod))
        if mod != "Mathlib" and not mod.startswith("Mathlib."):
            violations.append(
                {
                    "file": rel,
                    "check": "standalone_imports",
                    "line": ln,
                    "detail": f"Disallowed non-Mathlib/local import: `import {mod}` (only `import Mathlib` allowed)",
                }
            )
    if not imports:
        violations.append(
            {
                "file": rel,
                "check": "standalone_imports",
                "line": 1,
                "detail": "Missing `import Mathlib` statement",
            }
        )

    # 2. Zero sorry / admit / escape hatches (on comment-stripped source)
    for label, pat in FORBIDDEN_SYNTAX_PATTERNS:
        for m in pat.finditer(code):
            ln = line_number_at(code, m.start())
            violations.append(
                {
                    "file": rel,
                    "check": "forbidden_syntax",
                    "line": ln,
                    "detail": f"Forbidden `{label}` token: `{m.group(0).strip()}`",
                }
            )

    # 3. Hygiene check (full raw text including comments & docstrings, plus code-only rules)
    for label, pat in HYGIENE_PATTERNS:
        for m in pat.finditer(raw):
            ln = line_number_at(raw, m.start())
            violations.append(
                {
                    "file": rel,
                    "check": "hygiene",
                    "line": ln,
                    "detail": f"Forbidden hygiene term ({label}): `{m.group(0)}`",
                }
            )
    for label, pat in CODE_HYGIENE_PATTERNS:
        for m in pat.finditer(code):
            ln = line_number_at(code, m.start())
            violations.append(
                {
                    "file": rel,
                    "check": "hygiene",
                    "line": ln,
                    "detail": f"Forbidden code hygiene identifier ({label}): `{m.group(0)}`",
                }
            )

    # 4. Required docstring sections (`Prior Art & Attribution`, `Scope & Non-Claims`)
    docs = extract_doc_comments(raw)
    joined_docs = "\n\n".join(docs)
    for section_name, pat in REQUIRED_DOC_SECTIONS:
        m = pat.search(joined_docs)
        if m is None:
            violations.append(
                {
                    "file": rel,
                    "check": "docstrings",
                    "line": 1,
                    "detail": f"Missing required docstring section: `{section_name}`",
                }
            )
        else:
            # Verify non-empty content follows the section heading before next heading or EOF
            after = joined_docs[m.end() :]
            # Strip trailing punctuation/colon on heading line
            nl = after.find("\n")
            rest = after[nl + 1 :] if nl != -1 else after.lstrip(" :-—")
            body_lines: list[str] = []
            for line in rest.splitlines():
                stripped = line.strip()
                if stripped.startswith("#"):
                    break
                if stripped:
                    body_lines.append(stripped)
            if not body_lines:
                violations.append(
                    {
                        "file": rel,
                        "check": "docstrings",
                        "line": 1,
                        "detail": f"Docstring section `{section_name}` has no content",
                    }
                )

    return violations


def run_lake_build(repo: Path, modules: list[str]) -> tuple[bool, list[dict], float]:
    """Run `lake build` on the target modules and verify 0 errors and 0 warnings."""
    violations: list[dict] = []
    cmd = ["lake", "build"] + modules
    t0 = time.monotonic()
    proc = subprocess.run(
        cmd,
        cwd=repo,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    elapsed = time.monotonic() - t0
    combined = (proc.stdout or "") + ("\n" + proc.stderr if proc.stderr else "")

    if proc.returncode != 0:
        violations.append(
            {
                "file": "<build>",
                "check": "lake_build",
                "line": 0,
                "detail": f"`{' '.join(cmd)}` exited with code {proc.returncode}:\n{combined.strip()}",
            }
        )
        return False, violations, elapsed

    warning_lines = [
        line.strip()
        for line in combined.splitlines()
        if WARNING_LINE_RE.search(line)
    ]
    if warning_lines:
        violations.append(
            {
                "file": "<build>",
                "check": "zero_warnings",
                "line": 0,
                "detail": "Build emitted warning(s):\n" + "\n".join(warning_lines),
            }
        )
        return False, violations, elapsed

    return True, violations, elapsed


def _run_axiom_batch(
    repo: Path, modules: list[str]
) -> tuple[bool, list[dict], str]:
    """Run a single `lake env lean` meta-check for a batch of compiled modules."""
    imports_block = "\n".join(f"import {m}" for m in modules)
    lean_src = f"""{imports_block}
import Lean

open Lean Elab Command

run_cmd do
  let env ← getEnv
  let some outPath ← IO.getEnv "STANDALONE_AUDIT_OUT" | throwError "missing STANDALONE_AUDIT_OUT"
  let some modListPath ← IO.getEnv "STANDALONE_AUDIT_MODS" | throwError "missing STANDALONE_AUDIT_MODS"
  let rawLines ← IO.FS.lines modListPath
  let h ← IO.FS.Handle.mk outPath .write
  for line in rawLines do
    let modStr := line.trimAscii.toString
    if modStr.isEmpty then continue
    let modName := modStr.toName
    let some idx := env.getModuleIdx? modName | throwError s!"module not loaded: {{modName}}"
    let mdata := env.header.moduleData[idx.toNat]!
    for name in mdata.constNames do
      let kind := match env.find? name with
        | some (.thmInfo _) => "theorem"
        | some (.defnInfo _) => "definition"
        | some (.inductInfo _) => "inductive"
        | some (.ctorInfo _) => "constructor"
        | some (.recInfo _) => "recursor"
        | some (.axiomInfo _) => "axiom"
        | some (.opaqueInfo _) => "opaque"
        | _ => "declaration"
      let axioms ← collectAxioms name
      let row := Json.arr #[
        toJson modName.toString,
        toJson name.toString,
        toJson kind,
        toJson (axioms.map (·.toString))
      ]
      h.putStrLn row.compress
"""
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp = Path(tmpdir)
        script_path = tmp / "check_axioms.lean"
        mods_path = tmp / "modules.txt"
        out_path = tmp / "axioms.jsonl"
        script_path.write_text(lean_src, encoding="utf-8")
        mods_path.write_text("\n".join(modules) + "\n", encoding="utf-8")
        env = dict(
            os.environ,
            STANDALONE_AUDIT_OUT=str(out_path),
            STANDALONE_AUDIT_MODS=str(mods_path),
        )
        proc = subprocess.run(
            ["lake", "env", "lean", str(script_path)],
            cwd=repo,
            env=env,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        combined = (proc.stdout or "") + ("\n" + proc.stderr if proc.stderr else "")
        if proc.returncode != 0:
            return False, [], combined.strip()
        rows: list[dict] = []
        if out_path.is_file():
            for line in out_path.read_text(encoding="utf-8").splitlines():
                if line.strip():
                    mod, decl, kind, axioms = json.loads(line)
                    rows.append(
                        {
                            "module": mod,
                            "declaration": decl,
                            "kind": kind,
                            "axioms": axioms,
                        }
                    )
        return True, rows, combined.strip()


def run_axiom_audit(
    repo: Path, module_to_rel: dict[str, str]
) -> tuple[list[dict], dict, float]:
    """Verify every declaration in every module uses only standard axioms and declares 0 axioms."""
    modules = sorted(module_to_rel.keys())
    violations: list[dict] = []
    all_rows: list[dict] = []
    t0 = time.monotonic()

    ok, rows, err = _run_axiom_batch(repo, modules)
    if ok:
        all_rows = rows
    elif len(modules) > 1 and "environment already contains" in err:
        # Standalone files may share top-level helper names; fall back to per-module checks.
        for mod in modules:
            ok_single, rows_single, err_single = _run_axiom_batch(repo, [mod])
            if ok_single:
                all_rows.extend(rows_single)
            else:
                violations.append(
                    {
                        "file": module_to_rel[mod],
                        "check": "axioms",
                        "line": 0,
                        "detail": f"Axiom meta-check failed for {mod}:\n{err_single}",
                    }
                )
    else:
        violations.append(
            {
                "file": "<axioms>",
                "check": "axioms",
                "line": 0,
                "detail": f"Axiom meta-check failed:\n{err}",
            }
        )

    elapsed = time.monotonic() - t0
    used_axioms: set[str] = set()
    decl_count = 0
    theorem_count = 0

    for row in all_rows:
        mod = row["module"]
        decl = row["declaration"]
        kind = row["kind"]
        axioms = set(row["axioms"])
        used_axioms |= axioms
        rel = module_to_rel.get(mod, mod)
        decl_count += 1
        if kind == "theorem":
            theorem_count += 1
        if kind == "axiom":
            violations.append(
                {
                    "file": rel,
                    "check": "axioms",
                    "line": 0,
                    "detail": f"Module declares custom axiom `{decl}`",
                }
            )
        extra = sorted(axioms - STANDARD_AXIOMS)
        if extra:
            violations.append(
                {
                    "file": rel,
                    "check": "axioms",
                    "line": 0,
                    "detail": f"Declaration `{decl}` depends on non-standard axiom(s): {extra}",
                }
            )

    stats = {
        "declarations": decl_count,
        "theorems": theorem_count,
        "axioms_used": sorted(used_axioms),
    }
    return violations, stats, elapsed


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Audit standalone Lean 4 proof files for build, axioms, isolation, hygiene, and docstrings."
    )
    parser.add_argument(
        "targets",
        nargs="*",
        help="Optional specific .lean file(s) or directory(ies) to audit (default: all configured proof roots).",
    )
    parser.add_argument(
        "--skip-build",
        action="store_true",
        help="Run static checks only (skip `lake build` and Lean kernel axiom check).",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        dest="emit_json",
        help="Print structured JSON output.",
    )
    args = parser.parse_args(argv)

    roots = configured_proof_roots(REPO_ROOT)
    files, stray_errors = discover_proof_files(REPO_ROOT, args.targets, roots)

    violations: list[dict] = [
        {"file": "<repo>", "check": "discovery", "line": 0, "detail": msg}
        for msg in stray_errors
    ]

    module_to_rel: dict[str, str] = {}
    for fp in files:
        rel = display_path(fp, REPO_ROOT)
        mod = file_to_module(fp, REPO_ROOT, roots)
        if mod is None:
            violations.append(
                {
                    "file": rel,
                    "check": "discovery",
                    "line": 0,
                    "detail": "File is outside repository root",
                }
            )
        else:
            module_to_rel[mod] = rel
        violations.extend(check_static_file(fp, REPO_ROOT))

    build_seconds = 0.0
    axiom_seconds = 0.0
    axiom_stats = {"declarations": 0, "theorems": 0, "axioms_used": []}

    if not args.skip_build and module_to_rel:
        modules = sorted(module_to_rel.keys())
        build_ok, build_violations, build_seconds = run_lake_build(REPO_ROOT, modules)
        violations.extend(build_violations)
        if build_ok:
            ax_violations, axiom_stats, axiom_seconds = run_axiom_audit(REPO_ROOT, module_to_rel)
            violations.extend(ax_violations)
    elif not args.skip_build and not module_to_rel and not args.targets:
        # Empty repo sanity check: ensure `lake build` succeeds cleanly.
        _, build_violations, build_seconds = run_lake_build(REPO_ROOT, [])
        violations.extend(build_violations)

    passed = len(violations) == 0
    report = {
        "passed": passed,
        "files_audited": len(files),
        "modules": sorted(module_to_rel.keys()),
        "build_seconds": round(build_seconds, 2),
        "axiom_check_seconds": round(axiom_seconds, 2),
        "declarations": axiom_stats["declarations"],
        "theorems": axiom_stats["theorems"],
        "axioms_used": axiom_stats["axioms_used"],
        "violation_count": len(violations),
        "violations": violations,
    }

    if args.emit_json:
        print(json.dumps(report, indent=2, ensure_ascii=False))
    else:
        status = "PASS" if passed else "FAIL"
        print(
            f"[{status}] Audited {report['files_audited']} file(s) "
            f"({report['theorems']} theorem(s), {report['declarations']} decl(s)) | "
            f"build={report['build_seconds']}s axioms={report['axiom_check_seconds']}s | "
            f"axioms_used={report['axioms_used']}"
        )
        for v in violations:
            loc = f"{v['file']}:{v['line']}" if v["line"] else v["file"]
            print(f"  - [{v['check']}] {loc}: {v['detail']}")

    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
