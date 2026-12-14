#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Read the unified configuration, check fonts, and build without installing dependencies or changing the system."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--font-mode", choices=("preview", "strict"))
    parser.add_argument("--preset", help="Preset ID or project-relative JSON path")
    parser.add_argument("--list-presets", action="store_true", help="List built-in JSON presets")
    parser.add_argument("--heading-style", choices=("numeric", "chinese", "chapter-chinese"))
    parser.add_argument("--degree", choices=("bachelor", "master"), help="Override the degree in config.typ")
    parser.add_argument("--output", choices=("thesis", "summary", "article"), help="Full thesis, master's B5 summary, or journal article")
    parser.add_argument("--edition", choices=("final", "review"))
    parser.add_argument("--out", type=Path, help="Output PDF path; defaults to a new task directory under /tmp")
    args = parser.parse_args()
    if args.list_presets:
        for file in sorted((ROOT / "presets").glob("*.json")):
            if file.name == "schema.json":
                continue
            try:
                preset = json.loads(file.read_text())
                name = preset["name"]
                if not isinstance(name, str) or not name.strip():
                    raise ValueError("name must be a non-empty string")
            except (ValueError, KeyError) as error:
                parser.exit(1, f"{file.name}: {error}\n")
            print(f"{file.stem}\t{name}")
        return 0
    overrides = {"degree": args.degree, "edition": args.edition,
                 "output": args.output, "font-mode": args.font_mode,
                 "preset": args.preset, "heading-style": args.heading_style}
    input_args = [item for key, value in overrides.items() if value is not None for item in ("--input", f"{key}={value}")]
    if not shutil.which("typst"):
        parser.exit(1, "Typst was not found. Set up Typst 0.15.1 or a compatible version before building.\n")
    task = Path(tempfile.mkdtemp(prefix="codex-modern-ahnu-thesis-", dir="/tmp"))
    env = dict(os.environ, TYPST_PACKAGE_CACHE_PATH=str(task / "packages"))
    font_args = ["--font-path", str(ROOT / "fonts")]
    print(f"Temporary directory: {task}", flush=True)

    def run(command):
        return subprocess.run(command, cwd=ROOT, env=env, text=True, capture_output=True, check=True)

    try:
        expression = """{ import "/config.typ": config;
            (kind: config.kind, degree: config.degree, preset-name: config.preset-name, edition: config.edition, output: config.output,
             font-mode: config.font-mode, fonts: config.fonts, preview-fonts: config.preview-fonts) }"""
        settings = json.loads(run(["typst", "eval", expression, "--root", str(ROOT),
            *input_args, *font_args]).stdout)
        mode = settings["font-mode"]
        fonts = settings["fonts" if mode == "strict" else "preview-fonts"]
        available = {line.strip().casefold() for line in run(["typst", "fonts", *font_args]).stdout.splitlines()}
        missing = [name for name in fonts.values() if name.casefold() not in available]
        if missing:
            parser.exit(1, "Missing fonts: " + ", ".join(missing) + ". Add appropriately licensed fonts to fonts/ before building. No PDF was generated.\n")
        name = f"{settings['degree'] or settings['kind']}-{settings['edition']}-{settings['output']}.pdf"
        output = (args.out or task / name).resolve()
        if not output.parent.is_dir():
            parser.exit(1, f"Output directory does not exist: {output.parent}\n")
        result = run(["typst", "compile", "--root", str(ROOT), *font_args, *input_args,
                      "--input", "fonts-confirmed=true",
                      "main.typ", str(output)])
        if result.stderr:
            print(result.stderr, file=sys.stderr)
            parser.exit(1, "Compilation produced diagnostics. Review them before using the PDF.\n")
        label = f"Degree: {settings['degree']}" if settings['degree'] else f"Document: {settings['kind']}"
        print(f"{label} | Preset: {settings['preset-name']} | Edition: {settings['edition']} | Output: {settings['output']}\nMode: {mode}\nPDF: {output}")
    except subprocess.CalledProcessError as error:
        print(error.stderr, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
