#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Verify all outputs, configuration switches, anonymization, numbering, and fixed line spacing using installed tools."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def compact(text):
    return re.sub(r"\s+", "", text)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work-dir", type=Path)
    args = parser.parse_args()
    for tool in ("typst", "pdftotext", "pdfinfo", "pdftocairo"):
        if not shutil.which(tool):
            parser.exit(1, f"Missing tool: {tool}. No software was installed.\n")
    work = (args.work_dir or Path(tempfile.mkdtemp(prefix="codex-modern-ahnu-thesis-", dir="/tmp"))).resolve()
    if not work.is_dir():
        parser.exit(1, "The working directory does not exist.\n")
    env = dict(os.environ, TYPST_PACKAGE_CACHE_PATH=str(work / "packages"), TMPDIR=str(work))

    # All fixtures and generated files stay in the requested temporary directory.
    project = Path(tempfile.mkdtemp(prefix="project-", dir=work))
    sources = [ROOT / n for n in ("main.typ", "references.bib", "scripts/build.py")]
    for directory, pattern in (("template", "*.typ"), ("content", "*.typ"), ("data", "*"),
                               ("assets", "*"), ("presets", "*.json"), ("docs", "*.typ")):
        sources += [source for source in (ROOT / directory).rglob(pattern) if source.is_file()]
    for source in sources:
        target = project / source.relative_to(ROOT)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
    (project / "fonts").symlink_to(ROOT / "fonts", target_is_directory=True)
    dissertation_example = (ROOT / "docs/dissertation/config.typ").read_text()
    (project / "config.typ").write_text(dissertation_example)

    def run(command, cwd=project, success=True):
        result = subprocess.run(command, cwd=cwd, env=env, text=True, capture_output=True)
        if success and (result.returncode or result.stderr):
            raise RuntimeError(result.stderr or result.stdout)
        return result

    def text(pdf):
        return run(["pdftotext", "-layout", str(pdf), "-"]).stdout

    def info(pdf):
        return run(["pdfinfo", str(pdf)]).stdout

    # Discover starter headings rather than depending on a particular research topic.
    chapter_files = sorted((ROOT / "content").glob("[0-9][0-9]-*.typ"))
    chapter_titles = [re.search(r"^= (.+?)(?: <[^>]+>)?$", source.read_text(), re.M)[1]
                      for source in chapter_files]
    first_title = chapter_titles[0]
    first_sections = re.findall(r"^== (.+)$", chapter_files[0].read_text(), re.M)
    outline_labels = [f"1{first_title}"] + [f"1.{i}{title}" for i, title in enumerate(first_sections, 1)]

    cases = (("bachelor", "bachelor", "final", "thesis"), ("master", "master", "final", "thesis"),
             ("review", "master", "review", "thesis"), ("summary", "master", "final", "summary"))

    def build(case):
        name, degree, edition, output = case
        pdf = work / f"{name}.pdf"
        run(["python3", "scripts/build.py", "--degree", degree, "--edition", edition,
             "--preset", degree, "--output", output, "--font-mode", "preview", "--out", str(pdf)])
        details = info(pdf)
        expected = "498.898 x 708.661" if output == "summary" else "595.276 x 841.89"
        assert expected in details, f"Incorrect paper size for {name}"
        return name, text(pdf), details

    with ThreadPoolExecutor(max_workers=4) as pool:
        documents = {name: (body, details) for name, body, details in pool.map(build, cases)}
    results = {f"{name}_pages": int(re.search(r"Pages:\s*(\d+)", details)[1])
               for name, (_, details) in documents.items()}
    for name in ("bachelor", "master", "review"):
        body, details = documents[name]
        rendered = compact(body)
        assert re.search(r"^\s*\[\d+\]", body, re.M), "Missing bibliography entries"
        assert re.search("\u56fe\\d+\\.\\d+", rendered) and re.search("\u8868\\d+\\.\\d+", rendered)
        assert all(compact(title) in rendered for title in chapter_titles)
        pages = body.split("\f")
        start = 1 if name == "bachelor" else (2 if name == "review" else 4)
        assert re.search(r"\n\s*I\s*$", pages[start])
        first_body = start + (3 if name != "bachelor" else 1)
        assert re.search(r"\n\s*1\s*$", pages[first_body])
        bbox = run(["pdftotext", "-bbox-layout", str(work / f"{name}.pdf"), "-"]).stdout
        layout_pages = [node for node in ET.fromstring(bbox).iter() if node.tag.endswith("page")]
        rows = []
        outline_page = start if name == "bachelor" else start + 2
        for line in layout_pages[outline_page].iter():
            if line.tag.endswith("line"):
                label = compact("".join(node.text or "" for node in line.iter() if node.tag.endswith("word")))
                if label.startswith(tuple(compact(title) for title in outline_labels)):
                    rows.append(float(line.attrib["yMin"]))
        assert len(rows) == len(outline_labels) and all(abs(b - a - 20) < 0.02 for a, b in zip(rows, rows[1:]))
        if name != "bachelor":
            for title, pattern in (("\u63d2\u56fe\u8868", "\u56fe\\d+\\.\\d+"), ("\u8868\u683c\u6e05\u5355", "\u8868\\d+\\.\\d+")):
                listed = next(p for p in pages if compact(p).startswith(title))
                assert re.search(pattern, compact(listed))
        if name == "master":
            titles = ("\u81f4\u8c22", "\u7b26\u53f7\u8868", "\u63d2\u56fe\u8868", "\u8868\u683c\u6e05\u5355", "\u53c2\u8003\u6587\u732e", "\u9644\u5f55A")
            indices = [next(i for i, p in enumerate(pages[first_body:]) if compact(p).startswith(title)) for title in titles]
            assert indices == sorted(indices)
        if name == "review":
            assert "Author:" not in details
            assert not re.search("^\\s*\u81f4\u8c22\\s*$", body, re.M)
            assert "\u4e13\u4e1a\u793a\u4f8b\u4e13\u4e1a" in compact(pages[0])
    results["pages_references_lists_and_review_metadata"] = True
    summary_source = (ROOT / "content/summary.typ").read_text()
    summary_titles = re.findall(r"^= (.+)$", summary_source, re.M)
    assert summary_titles and all(compact(title) in compact(documents["summary"][0]) for title in summary_titles)
    results["starter_chapters_and_summary_sections"] = True

    original = dissertation_example
    # Fixtures define their own layout instead of inheriting manuscript overrides.
    original = re.sub(r"(?ms)^  layout:.*?(?=^\))", "  layout: (:),\n", original, count=1)
    for key, value in (("degree", '"bachelor"'), ("preset", "auto"), ("edition", '"final"'), ("output", '"thesis"'), ("font-mode", '"preview"')):
        original = re.sub(rf'\b{key}: (?:auto|"[^"\n]*")', f'{key}: {value}', original, count=1)
    original = re.sub(r'\bauthor: "[^"\n]*"', 'author: "SharedAuthorSentinel"', original, count=1)
    for degree, label in (("bachelor", "\u672c\u79d1\u5b66\u751f\u6bd5\u4e1a\u8bba\u6587"), ("master", "\u7855\u58eb\u5b66\u4f4d\u8bba\u6587")):
        (project / "config.typ").write_text(original.replace('degree: "bachelor"', f'degree: "{degree}"', 1))
        pdf = work / f"configured-{degree}.pdf"
        run(["python3", "scripts/build.py", "--out", str(pdf)], cwd=project)
        rendered = compact(text(pdf))
        assert label in rendered and "SharedAuthorSentinel" in rendered
        assert compact(first_title) in rendered
    results["config_only_degree_switch_preserves_manuscript"] = True
    overridden = work / "overridden.pdf"
    run(["python3", "scripts/build.py", "--degree", "bachelor", "--out", str(overridden)], cwd=project)
    assert "\u672c\u79d1\u5b66\u751f\u6bd5\u4e1a\u8bba\u6587" in compact(text(overridden))
    results["cli_overrides_saved_degree"] = True
    school_cases = (
        ("bachelor", "\u793a\u4f8b\u6587\u79d1\u5b66\u9662", "\u793a\u4f8b\u6587\u79d1\u4e13\u4e1a", "\u6587\u5b66\u5b66\u58eb", "chinese"),
        ("master", "\u793a\u4f8b\u7406\u5de5\u5b66\u9662", "\u793a\u4f8b\u5de5\u79d1\u4e13\u4e1a", "\u5de5\u5b66\u7855\u58eb", "numeric"),
    )
    for degree, college, major, degree_name, style in school_cases:
        configured = original.replace('degree: "bachelor"', f'degree: "{degree}"', 1)
        for key, value in (("college", college), ("major", major)):
            configured = re.sub(rf'\b{key}: "[^"\n]*"', f'{key}: "{value}"', configured, count=1)
        configured = configured.replace('degree-name: auto', f'degree-name: "{degree_name}"', 1)
        configured = configured.replace('heading-style: auto', f'heading-style: "{style}"', 1)
        if degree == "bachelor":
            configured = configured.replace('layout: (:)', 'layout: (body-font: "song", section-font: "hei", caption-font: "hei", chapter-size: 16pt)', 1)
        (project / "config.typ").write_text(configured)
        pdf = work / f"college-{degree}.pdf"
        run(["python3", "scripts/build.py", "--out", str(pdf)], cwd=project)
        rendered = compact(text(pdf))
        assert college in rendered and major in rendered
        assert "\u751f\u547d\u79d1\u5b66\u5b66\u9662" not in rendered and "\u7406\u5b66\u7855\u58eb" not in rendered
        if style == "chinese":
            assert "\u4e00、" + compact(first_title) in rendered and "（\u4e00）" + compact(first_sections[0]) in rendered
        else:
            assert degree_name in rendered
    results["arbitrary_college_degree_name_heading_and_font_overrides"] = True
    life = work / "life-sciences.pdf"
    run(["python3", "scripts/build.py", "--degree", "bachelor", "--preset", "life-sciences", "--out", str(life)])
    assert int(re.search(r"Pages:\s*(\d+)", info(life))[1]) == results["bachelor_pages"] + 3
    results["college_preset_adds_only_verified_forms"] = True
    custom = {
        "name": "Custom master test", "extends": "master",
        "layout": {"margin": {"left": "3.2cm"}, "body-line-height": "22pt", "outline-line-height": "24pt",
                   "chapter-align": "left", "preview-fonts": {"song": "Noto Sans CJK SC"}},
    }
    (project / "user.json").write_text(json.dumps(custom, ensure_ascii=False))
    configured = original.replace('degree: "bachelor"', 'degree: auto', 1).replace('preset: auto', 'preset: "user.json"', 1)
    configured = configured.replace('layout: (:)', 'layout: (margin: (top: 3.1cm), chapter-size: 17pt)', 1)
    (project / "config.typ").write_text(configured)
    custom_pdf = work / "custom-preset.pdf"
    run(["python3", "scripts/build.py", "--out", str(custom_pdf)], cwd=project)
    values = json.loads(run(["typst", "eval", '{ import "/config.typ": config; (name: config.preset-name, degree: config.degree, left: config.margin.left / 1cm, top: config.margin.top / 1cm, right: config.margin.right / 1cm, chapter: config.chapter-size / 1pt, font: config.preview-fonts.latin) }', "--root", str(project)], cwd=project).stdout)
    assert values["name"] == custom["name"] and values["degree"] == "master"
    assert abs(values["left"] - 3.2) < 1e-9 and abs(values["top"] - 3.1) < 1e-9 and abs(values["right"] - 2.8) < 1e-9
    assert values["chapter"] == 17 and values["font"] == "Libertinus Serif"
    custom_bbox = ET.fromstring(run(["pdftotext", "-bbox-layout", str(custom_pdf), "-"]).stdout)
    custom_pages = [node for node in custom_bbox.iter() if node.tag.endswith("page")]
    positions = []
    for line in custom_pages[6].iter():
        if line.tag.endswith("line"):
            label = compact("".join(node.text or "" for node in line.iter() if node.tag.endswith("word")))
            if label.startswith(tuple(compact(title) for title in outline_labels)):
                positions.append(float(line.attrib["yMin"]))
    assert len(positions) == len(outline_labels) and all(abs(b - a - 24) < 0.02 for a, b in zip(positions, positions[1:]))
    first_chapter = [line for page in custom_pages for line in page.iter() if line.tag.endswith("line") and
                     float(line.attrib["yMin"]) > 65 and
                     compact("".join(node.text or "" for node in line.iter() if node.tag.endswith("word"))) == "1" + compact(first_title)]
    assert len(first_chapter) == 1 and float(first_chapter[0].attrib["xMin"]) < 140
    results["custom_json_inheritance_units_deep_merge_and_outline_spacing"] = True
    department = {"name": "Custom college test", "extends": "bachelor", "layout": {"chapter-size": "16pt"}}
    (project / "presets/dissertation/department.json").write_text(json.dumps(department, ensure_ascii=False))
    listed = run(["python3", "scripts/build.py", "--list-presets"], cwd=project).stdout
    assert "department" in listed and department["name"] in listed
    (project / "config.typ").write_text(original)
    run(["python3", "scripts/build.py", "--preset", "dissertation/department", "--degree", "bachelor", "--out", str(work / "department.pdf")], cwd=project)
    results["new_json_preset_without_code_changes"] = True
    for flags in (("--degree", "bachelor", "--edition", "review"), ("--degree", "bachelor", "--output", "summary"),
                  ("--preset", "master", "--degree", "bachelor"), ("--college-preset", "general"), ("--target", "master"), ("--mode", "preview")):
        failure = run(["python3", "scripts/build.py", *flags, "--out", str(work / "invalid.pdf")], success=False)
        assert failure.returncode != 0 and not (work / "invalid.pdf").exists()
    invalid_presets = (
        {"name": "Invalid unit", "extends": "master", "layout": {"body-size": "12px"}},
        {"name": "Misspelled key", "extends": "master", "layout": {"body-szie": "12pt"}},
        {"name": "Invalid type", "extends": "master", "layout": {"include-symbols": "yes"}},
        {"extends": "master", "layout": {}},
        {"name": "Cross-degree", "extends": "bachelor", "degree": "master", "layout": {}},
    )
    for invalid in invalid_presets:
        (project / "invalid.json").write_text(json.dumps(invalid, ensure_ascii=False))
        failure = run(["python3", "scripts/build.py", "--preset", "invalid.json", "--degree", "master", "--out", str(work / "invalid.pdf")], cwd=project, success=False)
        assert failure.returncode != 0 and not (work / "invalid.pdf").exists()
    (project / "cycle-a.json").write_text(json.dumps({"name": "Cycle A", "extends": "cycle-b.json", "layout": {}}))
    (project / "cycle-b.json").write_text(json.dumps({"name": "Cycle B", "extends": "cycle-a.json", "layout": {}}))
    failure = run(["python3", "scripts/build.py", "--preset", "cycle-a.json", "--degree", "master"], cwd=project, success=False)
    assert failure.returncode != 0 and "Cyclic preset inheritance" in failure.stderr
    results["invalid_json_and_inheritance_cycles_rejected"] = True
    guard = run(["typst", "compile", "--root", str(project), "--input", "font-mode=strict", "main.typ", str(work / "unconfirmed.pdf")], success=False)
    assert guard.returncode != 0 and "Strict font mode has not been confirmed" in guard.stderr
    results["invalid_options_and_strict_guard"] = True

    fixture = '''#import "config.typ": settings
#import "template/config.typ": resolve-config
#import "template/dissertation.typ": dissertation
#import "template/dissertation.typ": appendix
#let c = resolve-config((..settings, degree: "DEGREE", edition: "EDITION", output: "thesis", font-mode: "preview",
  author: "PrivateAuthorSentinel", author-en: "PrivateEnglishSentinel", student-id: "PrivateIdSentinel",
  supervisor: "PrivateSupervisorSentinel", committee: ((name: "PrivateCommitteeSentinel", title: "\u6559\u6388", affiliation: "PrivateAffiliationSentinel"),),
  layout: (include-forms: false, heading-style: "chinese", object-numbering: "NUMBERING", show-statement-placeholder: false)))
#dissertation(c, declaration: [PrivateDeclarationSentinel], acknowledgements: [PrivateAcknowledgementSentinel],
  appendices: [
    #appendix[\u7532][#figure(table(columns: 1, [a]), caption: [\u7532\u8868]) <a> $ a = 1 $ <ae>]
    #appendix[\u4e59][#figure(table(columns: 1, [b]), caption: [\u4e59\u8868]) <b> $ b = 1 $ <be>
      \u9644\u5f55\u5f15\u7528：@a，@b，@ae，@be。]
  ], [
  = \u7b2c\u4e00\u7ae0
  bodyone\\ bodytwo\\ bodythree
  #figure(table(columns: 1, inset: 0pt, [tableone\\ tabletwo\\ tablethree]), caption: [\u591a\u884c\u8868\u683c])
  #figure(rect(width: 1cm, height: 1cm), caption: [\u7b2c\u4e00\u56fe]) <first>
  $ x = 1 $ <one>
  = \u7b2c\u4e8c\u7ae0
  #figure(rect(width: 1cm, height: 1cm), caption: [\u7b2c\u4e8c\u56fe]) <second>
  $ x = 2 $ <two>
  \u8de8\u7ae0\u5f15\u7528：@first，@second，@one，@two。
])
'''
    (project / "config.typ").write_text(original)
    for degree, edition, numbering in (("bachelor", "final", "chapter"), ("bachelor", "final", "continuous"),
                                      ("master", "final", "chapter"), ("master", "final", "continuous"), ("master", "review", "chapter")):
        name = f"{degree}-{edition}-{numbering}"
        source, pdf = project / f"{name}.typ", work / f"{name}.pdf"
        source.write_text(fixture.replace("DEGREE", degree).replace("EDITION", edition).replace("NUMBERING", numbering))
        run(["typst", "compile", "--root", str(project), str(source), str(pdf)])
        rendered = compact(text(pdf))
        expected = "\u8de8\u7ae0\u5f15\u7528：\u56fe1.1，\u56fe2.1，\u5f0f(1.1)，\u5f0f(2.1)。" if numbering == "chapter" else "\u8de8\u7ae0\u5f15\u7528：\u56fe1，\u56fe2，\u5f0f(1)，\u5f0f(2)。"
        assert expected in rendered
        assert "\u9644\u5f55\u5f15\u7528：\u8868A1，\u8868B1，\u5f0f(A1)，\u5f0f(B1)。" in rendered
        if edition == "review":
            assert "Private" not in rendered + info(pdf)
        if edition == "final" and numbering == "chapter":
            if degree == "master":
                assert "PrivateCommitteeSentinel" in rendered and "PrivateDeclarationSentinel" in rendered
            bbox = run(["pdftotext", "-bbox", str(pdf), "-"]).stdout
            words = {node.text: float(node.attrib["yMin"]) for node in ET.fromstring(bbox).iter()
                     if node.tag.endswith("word") and node.text and "yMin" in node.attrib}
            pairs = [("bodyone", "bodytwo", 20), ("bodytwo", "bodythree", 20)]
            if degree == "master":
                pairs += [("tableone", "tabletwo", 15), ("tabletwo", "tablethree", 15)]
            for a, b, gap in pairs:
                assert abs(words[b] - words[a] - gap) < 0.02
    results["shared_numbering_appendices_privacy_and_fixed_lines"] = True
    empty_source = project / "text-only.typ"
    empty_source.write_text('''#import "config.typ": settings
#import "template/config.typ": resolve-config
#import "template/dissertation.typ": dissertation
#show: dissertation.with(resolve-config((..settings, degree: "master", font-mode: "preview")))
= \u7eaf\u6587\u5b57\u7ae0\u8282
\u4e0d\u5305\u542b\u56fe\u8868\u7684\u6b63\u6587。
''')
    empty_pdf = work / "text-only.pdf"
    run(["typst", "compile", "--root", str(project), str(empty_source), str(empty_pdf)])
    assert "\u63d2\u56fe\u8868" not in compact(text(empty_pdf)) and "\u8868\u683c\u6e05\u5355" not in compact(text(empty_pdf))
    results["empty_figure_lists_omitted"] = True

    (project / "config.typ").write_text(dissertation_example)
    # Historical sample: exercise the actual preset, then the optional materials and long content.
    for edition, output in (("final", "thesis"), ("review", "thesis"), ("final", "summary")):
        pdf = work / f"sample-2024-{edition}-{output}.pdf"
        run(["typst", "compile", "--root", str(project), "--font-path", str(ROOT / "fonts"),
             "--input", "preset=master-2024", "--input", f"edition={edition}",
             "--input", f"output={output}", str(project / "main.typ"), str(pdf)])
        rendered = compact(text(pdf))
        if output == "summary":
            assert "498.898 x 708.661" in info(pdf)
            continue
        pages = [compact(p) for p in text(pdf).split("\f") if compact(p)]
        assert "\u7b2c\u4e00\u7ae0" + compact(first_title) in rendered
        assert "\u56fe4-1" in rendered and "\u88684-1" in rendered and "\u5f0f(3-1)" in rendered
        abbreviations_page = next(i for i, p in enumerate(pages) if p.startswith("\u7f29\u7565\u8bcd\u5bf9\u7167\u8868"))
        body_page = next(i for i, p in enumerate(pages) if p.startswith("\u7b2c\u4e00\u7ae0" + compact(first_title)))
        assert abbreviations_page < body_page and pages[abbreviations_page].endswith("IV")
        assert pages[body_page].endswith("1")
        assert not any(p.startswith(("\u81f4\u8c22", "\u7b26\u53f7\u8868", "\u63d2\u56fe\u8868", "\u8868\u683c\u6e05\u5355", "\u5b66\u4f4d\u8bba\u6587\u7b54\u8fa9\u7b7e\u540d\u9875", "\u58f0\u660e\u4e0e\u6388\u6743\u6750\u6599")) for p in pages)
        assert "\u7f29\u7565\u8bcd\u5bf9\u7167\u8868" not in next(p for p in pages if p.startswith("\u76ee\u5f55"))
        bbox = ET.fromstring(run(["pdftotext", "-bbox", str(pdf), "-"]).stdout)
        words = [w for w in bbox.iter() if w.tag.endswith("word")]
        # Bibliography uses the same centered 18pt chapter title, without a colon.
        assert "\u53c2\u8003\u6587\u732e：" not in rendered
        bib = next(w for w in words if w.text == "\u53c2\u8003\u6587\u732e" and float(w.attrib["yMin"]) > 65
                   and float(w.attrib["yMax"]) - float(w.attrib["yMin"]) > 17.9)
        assert abs((float(bib.attrib["xMin"]) + float(bib.attrib["xMax"])) / 2 - 595.276 / 2) < 0.1
        assert 17.9 < float(bib.attrib["yMax"]) - float(bib.attrib["yMin"]) < 18.1
        if edition == "review":
            assert "Author:" not in info(pdf)
            assert not any(value in rendered for value in ("\u793a\u4f8b\u540c\u5b66", "ShiliTongxue", "2023000000", "\u793a\u4f8b\u6559\u5e08"))
    results["historical_sample_outputs_structure_numbering_and_bibliography"] = True

    sample_fixture = '''#import "config.typ": settings
#import "template/config.typ": resolve-config
#import "template/dissertation.typ": dissertation, appendix
#let c = resolve-config((..settings, preset: "master-2024", degree: auto,
  title: "\u957f\u9898\u76ee\u6362\u884c\u9a8c\u8bc1：\u9762\u5411\u590d\u6742\u7814\u7a76\u573a\u666f\u7684\u8bba\u6587\u6392\u7248\u8bbe\u8ba1\u53ca\u5176\u8de8\u9875\u9762\u4e00\u81f4\u6027\u9a8c\u8bc1\u65b9\u6cd5\u7814\u7a76",
  title-en: "A Long English Title for Validating Automatic Line Wrapping and Consistent Layout Across Thesis Pages",
  author: "PrivateSampleAuthor", author-en: "PrivateSampleEnglish", student-id: "PrivateSampleId",
  supervisor: "PrivateSampleSupervisor", completion-date: "\u4e8c〇\u4e8c\u56db\u5e74\u4e94\u6708",
  edition: "EDITION", font-mode: "preview",
  committee: ((name: "PrivateSampleCommittee", title: "\u6559\u6388", affiliation: "PrivateSampleAffiliation"),),
  layout: (show-signature-page: true, include-object-lists: true, include-acknowledgements: true,
    include-symbols: true, abbreviations-outlined: true)))
#dissertation(c,
  abstract-zh: [#for i in range(55) { [\u8de8\u9875\u6458\u8981\u9a8c\u8bc1。\u7814\u7a76\u76ee\u7684、\u65b9\u6cd5、\u7ed3\u679c\u4e0e\u7ed3\u8bba\u5e94\u4fdd\u6301\u5b8c\u6574，\u884c\u8ddd\u548c\u9875\u7801\u5728\u8de8\u9875\u540e\u4ecd\u4fdd\u6301\u4e00\u81f4。]; parbreak() }],
  keywords-zh: ("\u8de8\u9875\u5173\u952e\u8bcd",),
  abbreviations: table(columns: (1fr, 2fr, 2fr), stroke: none,
    table.header([\u7f29\u7565\u8bcd], [\u82f1\u6587\u5168\u79f0], [\u4e2d\u6587\u5168\u79f0]),
    ..range(90).map(i => ([ABR#i], [Abbreviation sample #i], [\u8de8\u9875\u7f29\u7565\u8bcd#i])).flatten()),
  declaration: [PrivateSampleDeclaration], acknowledgements: [PrivateSampleAcknowledgement],
  symbols: [SymbolSentinel],
  references: bibliography("references.bib", title: [\u53c2\u8003\u6587\u732e], style: c.bibliography-style),
  appendices: [#appendix[\u6d4b\u8bd5\u9644\u5f55][#figure(table(columns: 1, [AppendixCell]), caption: [AppendixCaption]) <app>
    \u9644\u5f55\u5f15\u7528：@app。]],
  [
    = NumberingOne <sample-chapter>
    == SectionOne
    === SubsectionOne
    CiteBefore #cite(<example-article>) CiteAfter.
    GroupBefore @example-article @example-book GroupAfter.
    ProseBefore #cite(<example-article>, form: "prose") ProseAfter.
    #figure(rect(width: 1cm, height: 1cm), caption: [FigureOne]) <f1>
    $ a = 1 $ <e1>
    = NumberingTwo
    #figure(rect(width: 1cm, height: 1cm), caption: [FigureTwo]) <f2>
    $ b = 2 $ <e2>
    \u8de8\u7ae0\u5f15\u7528：@f1，@f2，@e1，@e2。
    \u7ae0\u8282\u5f15\u7528：@sample-chapter。
  ])
'''
    for edition in ("final", "review"):
        source = project / f"sample-long-{edition}.typ"
        source.write_text(sample_fixture.replace("EDITION", edition))
        pdf = work / f"sample-long-{edition}.pdf"
        run(["typst", "compile", "--root", str(project), str(source), str(pdf)])
        rendered = compact(text(pdf))
        assert "1.1.1SubsectionOne" in rendered and "\u8de8\u9875\u5173\u952e\u8bcd" in rendered
        assert "\u8de8\u7ae0\u5f15\u7528：\u56fe1-1，\u56fe2-1，\u5f0f(1-1)，\u5f0f(2-1)。" in rendered
        assert "\u7ae0\u8282\u5f15\u7528：\u7b2c\u4e00\u7ae0。" in rendered
        assert "\u9644\u5f55\u5f15\u7528：\u8868A1。" in rendered
        assert "ABR89" in rendered and "SymbolSentinel" in rendered
        pages = [compact(p) for p in text(pdf).split("\f") if compact(p)]
        assert sum("\u8de8\u9875\u6458\u8981\u9a8c\u8bc1" in p for p in pages) > 1
        assert sum("Abbreviationsample" in p for p in pages) > 1
        contents_page = next(p for p in pages if p.startswith("\u76ee\u5f55"))
        assert "\u7f29\u7565\u8bcd\u5bf9\u7167\u8868" in contents_page and "SubsectionOne" not in contents_page
        assert any("\u7f29\u7565\u8bcd\u5bf9\u7167\u8868" in compact(line) and line.strip().endswith("VII")
                   for line in text(pdf).splitlines())
        figure_list = next(p for p in pages if p.startswith("\u63d2\u56fe\u8868"))
        assert "\u56fe1-1" in figure_list and "\u56fe2-1" in figure_list
        bbox = ET.fromstring(run(["pdftotext", "-bbox", str(pdf), "-"]).stdout)
        layout_pages = [node for node in bbox.iter() if node.tag.endswith("page")]
        words = next([w for w in page.iter() if w.tag.endswith("word")]
                     for page in layout_pages if any(w.text == "CiteBefore" for w in page.iter()))
        before = next(i for i, w in enumerate(words) if w.text == "CiteBefore")
        after = next(w for w in words if w.text == "CiteAfter.")
        cited = [w for w in words if float(w.attrib["xMin"]) >= float(words[before].attrib["xMax"]) - 0.01
                 and float(w.attrib["xMax"]) <= float(after.attrib["xMin"]) + 0.01
                 and abs(float(w.attrib["yMin"]) - float(words[before].attrib["yMin"])) < 10]
        assert "".join(w.text for w in cited) == "[1]"
        assert all(float(w.attrib["yMin"]) < float(words[before].attrib["yMin"]) for w in cited)
        assert all(float(w.attrib["yMax"]) - float(w.attrib["yMin"]) < 11 for w in cited)
        grouped = compact(text(pdf)).split("GroupBefore", 1)[1].split("GroupAfter", 1)[0]
        assert grouped in ("[1,2]", "[1-2]", "[1–2]")
        if edition == "review":
            assert "PrivateSample" not in rendered + info(pdf)
        else:
            assert all(name in rendered for name in ("PrivateSampleCommittee", "PrivateSampleDeclaration", "PrivateSampleAcknowledgement"))
    results["sample_long_content_optional_materials_lists_superscripts_and_anonymization"] = True

    header_fixture = r'''#import "config.typ": settings
#import "template/config.typ": resolve-config
#import "template/dissertation.typ": dissertation, appendix
#let c = resolve-config((..settings, preset: "PRESET", degree: auto, edition: "final", font-mode: "preview",
  layout: (show-chapter-header: ENABLED, include-forms: false,
    show-signature-page: false, show-statement-placeholder: false)))
#dissertation(c,
  abstract-zh: [FrontAbstractSentinel #if c.degree == "master" { pagebreak(); [FrontAbstractContinuationSentinel] }],
  abstract-en: [FrontEnglishSentinel #if c.degree == "master" { pagebreak(); [FrontEnglishContinuationSentinel] }],
  abbreviations: [FrontAbbreviationSentinel],
  references: [#pagebreak() #heading(level: 1, numbering: none)[ReferencesSentinel] ReferencesBodySentinel],
  appendices: [#pagebreak() #appendix[AppendixSentinel][AppendixBodySentinel]],
  [
    = HeaderOne
    BodyOneSentinel
    == SectionMustNotReplaceHeader
    SectionBodySentinel
    #pagebreak()
    ContinuationSentinel
    #pagebreak()
    = HeaderTwo
    BodyTwoSentinel
  ])
'''
    for preset in ("bachelor", "life-sciences", "master", "master-2024"):
        source, pdf = project / f"headers-{preset}.typ", work / f"headers-{preset}.pdf"
        source.write_text(header_fixture.replace("PRESET", preset).replace("ENABLED", "true"))
        run(["typst", "compile", "--root", str(project), str(source), str(pdf)])
        root = ET.fromstring(run(["pdftotext", "-bbox", str(pdf), "-"]).stdout)
        pages = [p for p in root.iter() if p.tag.endswith("page")]
        page_words = [[w for w in p.iter() if w.tag.endswith("word")] for p in pages]

        def page_of(sentinel):
            return next(i for i, words in enumerate(page_words) if any(w.text == sentinel for w in words))

        def header_on(i):
            words = sorted((w for w in page_words[i] if float(w.attrib["yMin"]) < 65),
                           key=lambda w: float(w.attrib["xMin"]))
            return compact("".join(w.text or "" for w in words))

        first = page_of("BodyOneSentinel")
        abstract_start = page_of("FrontAbstractSentinel")
        assert all(header_on(i) == "" for i in range(abstract_start)), "Header appeared before the abstract"
        assert header_on(abstract_start) == "\u6458\u8981"
        prefix = "\u7b2c\u4e00\u7ae0" if preset == "master-2024" else "1"
        second_prefix = "\u7b2c\u4e8c\u7ae0" if preset == "master-2024" else "2"
        assert header_on(first) == ("\u6458\u8981" if preset in ("bachelor", "life-sciences") else prefix + "HeaderOne")
        if preset in ("master", "master-2024"):
            assert header_on(page_of("FrontAbstractContinuationSentinel")) == "\u6458\u8981"
            assert header_on(page_of("FrontEnglishSentinel")) == "Abstract"
            assert header_on(page_of("FrontEnglishContinuationSentinel")) == "Abstract"
            toc = next(i for i, words in enumerate(page_words) if any("SectionMustNotReplaceHeader" in (w.text or "") for w in words)
                       and header_on(i) == "\u76ee\u5f55")
            assert toc < first
        if preset == "master-2024":
            assert header_on(page_of("FrontAbbreviationSentinel")) == "\u7f29\u7565\u8bcd\u5bf9\u7167\u8868"
        assert header_on(page_of("ContinuationSentinel")) == prefix + "HeaderOne"
        assert header_on(page_of("BodyTwoSentinel")) == second_prefix + "HeaderTwo"
        assert header_on(page_of("ReferencesBodySentinel")) == "ReferencesSentinel"
        assert header_on(page_of("AppendixBodySentinel")) == "\u9644\u5f55AAppendixSentinel"
        header_words = [w for w in page_words[first] if float(w.attrib["yMin"]) < 65]
        left = min(float(w.attrib["xMin"]) for w in header_words)
        right = max(float(w.attrib["xMax"]) for w in header_words)
        assert abs((left + right) / 2 - float(pages[first].attrib["width"]) / 2) < 1
        svg = run(["pdftocairo", "-f", str(first + 1), "-l", str(first + 1), "-svg", str(pdf), "-"]).stdout
        assert any(abs(float(node.attrib.get("stroke-width", "0")) - 0.75) < 0.001
                   for node in ET.fromstring(svg).iter()), "Missing 0.75pt header rule"
    disabled_source, disabled_pdf = project / "headers-disabled.typ", work / "headers-disabled.pdf"
    disabled_source.write_text(header_fixture.replace("PRESET", "master-2024").replace("ENABLED", "false"))
    run(["typst", "compile", "--root", str(project), str(disabled_source), str(disabled_pdf)])
    disabled = ET.fromstring(run(["pdftotext", "-bbox", str(disabled_pdf), "-"]).stdout)
    assert not any(w.tag.endswith("word") and float(w.attrib["yMin"]) < 65 for w in disabled.iter())
    results["chapter_headers_abstracts_contents_chapters_continuations_back_matter_and_disable"] = True
    # Journal fixtures carry only journal metadata, independently of dissertation examples.
    starter = (ROOT / "config.typ").read_text()
    journal_example = (ROOT / "docs/journal/config.typ").read_text()
    for preset, configured in (("journal/journal-lite", starter), ("journal/journal", journal_example)):
        (project / "config.typ").write_text(configured)
        pdf = work / (preset.replace("/", "-") + ".pdf")
        run(["python3", "scripts/build.py", "--preset", preset, "--out", str(pdf)])
        assert compact(first_title) in compact(text(pdf))
        assert "论文中文题目" in compact(text(pdf))
    results["journal_full_and_lite_build_without_dissertation_metadata"] = True

    def evaluate(settings, success=True):
        expression = ('{ import "/template/config.typ": resolve-config; '
                      + 'let c = resolve-config(' + settings + '); '
                      + '(kind: c.kind, output: c.output, preset: c.preset-path, '
                      + 'has-student-id: "student-id" in c, has-journal: "journal" in c) }')
        return run(["typst", "eval", expression, "--root", str(project)], success=success)

    minimal = '(preset: "journal/journal-lite", title: "Minimal", author: "Author", journal: (affiliation: [Institute],), layout: (english-placement: "none"))'
    values = json.loads(evaluate(minimal).stdout)
    assert values["output"] == "article" and not values["has-student-id"]
    assert json.loads(evaluate(minimal.replace('journal/journal-lite', 'journal-lite')).stdout) == values
    failure = evaluate(minimal.replace('journal/journal-lite', 'journal/journal'), success=False)
    assert failure.returncode != 0 and "journal.year" in failure.stderr
    failure = evaluate(minimal.replace('english-placement: "none"', 'english-placement: "after-body"'), success=False)
    assert failure.returncode != 0 and "title-en" in failure.stderr
    failure = evaluate(minimal.replace('affiliation: [Institute]', 'affiliation: "  "'), success=False)
    assert failure.returncode != 0 and "journal.affiliation" in failure.stderr
    failure = evaluate(minimal.replace('affiliation: [Institute]', 'affiliation: [Institute], first-page: 0'), success=False)
    assert failure.returncode != 0 and "journal.first-page" in failure.stderr
    failure = evaluate(minimal.replace('journal/journal-lite', 'dissertation/master'), success=False)
    assert failure.returncode != 0 and "title-en" in failure.stderr
    summary_settings = '(preset: "dissertation/master", output: "summary", edition: "review", title: "Summary")'
    values = json.loads(evaluate(summary_settings).stdout)
    assert values["output"] == "summary" and not values["has-journal"]
    results["active_fields_defaults_required_metadata_and_legacy_aliases"] = True

    (work / "validation.json").write_text(json.dumps(results, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps(results, ensure_ascii=False, indent=2))
    print(f"Verification directory: {work}")


if __name__ == "__main__":
    main()
