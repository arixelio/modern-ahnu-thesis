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
    for tool in ("typst", "pdftotext", "pdfinfo"):
        if not shutil.which(tool):
            parser.exit(1, f"Missing tool: {tool}. No software was installed.\n")
    work = (args.work_dir or Path(tempfile.mkdtemp(prefix="codex-modern-ahnu-thesis-", dir="/tmp"))).resolve()
    if not work.is_dir():
        parser.exit(1, "The working directory does not exist.\n")
    env = dict(os.environ, TYPST_PACKAGE_CACHE_PATH=str(work / "packages"))

    def run(command, cwd=ROOT, success=True):
        result = subprocess.run(command, cwd=cwd, env=env, text=True, capture_output=True)
        if success and (result.returncode or result.stderr):
            raise RuntimeError(result.stderr or result.stdout)
        return result

    def text(pdf):
        return run(["pdftotext", "-layout", str(pdf), "-"]).stdout

    def info(pdf):
        return run(["pdfinfo", str(pdf)]).stdout

    # Discover starter headings rather than depending on a particular research topic.
    chapter_files = sorted((ROOT / "thesis/content").glob("[0-9][0-9]-*.typ"))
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
        assert re.search(r"图\d+\.\d+", rendered) and re.search(r"表\d+\.\d+", rendered)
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
            for title, pattern in (("插图表", r"图\d+\.\d+"), ("表格清单", r"表\d+\.\d+")):
                listed = next(p for p in pages if compact(p).startswith(title))
                assert re.search(pattern, compact(listed))
        if name == "master":
            titles = ("致谢", "符号表", "插图表", "表格清单", "参考文献", "附录A")
            indices = [next(i for i, p in enumerate(pages[first_body:]) if compact(p).startswith(title)) for title in titles]
            assert indices == sorted(indices)
        if name == "review":
            assert "Author:" not in details
            assert not re.search(r"^\s*致谢\s*$", body, re.M)
            assert "专业示例专业" in compact(pages[0])
    results["pages_references_lists_and_review_metadata"] = True
    summary_source = (ROOT / "thesis/content/summary.typ").read_text()
    summary_titles = re.findall(r"^= (.+)$", summary_source, re.M)
    assert summary_titles and all(compact(title) in compact(documents["summary"][0]) for title in summary_titles)
    results["starter_chapters_and_summary_sections"] = True

    # Use a minimal project copy for configuration and numbering fixtures; keep all experiments under /tmp.
    project = work / "project"
    project.mkdir(exist_ok=True)
    sources = [ROOT / n for n in ("config.typ", "main.typ", "thesis/references.bib", "scripts/build.py")]
    sources += list((ROOT / "template").glob("*.typ")) + list((ROOT / "thesis/content").glob("*.typ"))
    sources += list((ROOT / "thesis/data").glob("*")) + list((ROOT / "presets").glob("*.json"))
    for source in sources:
        target = project / source.relative_to(ROOT)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
    (project / "fonts").mkdir(exist_ok=True)
    original = (project / "config.typ").read_text()
    for key, value in (("degree", '"bachelor"'), ("preset", "auto"), ("edition", '"final"'), ("output", '"thesis"'), ("font-mode", '"preview"')):
        original = re.sub(rf'\b{key}: (?:auto|"[^"\n]*")', f'{key}: {value}', original, count=1)
    original = re.sub(r'\bauthor: "[^"\n]*"', 'author: "SharedAuthorSentinel"', original, count=1)
    for degree, label in (("bachelor", "本科学生毕业论文"), ("master", "硕士学位论文")):
        (project / "config.typ").write_text(original.replace('degree: "bachelor"', f'degree: "{degree}"', 1))
        pdf = work / f"configured-{degree}.pdf"
        run(["python3", "scripts/build.py", "--out", str(pdf)], cwd=project)
        rendered = compact(text(pdf))
        assert label in rendered and "SharedAuthorSentinel" in rendered
        assert compact(first_title) in rendered
    results["config_only_degree_switch_preserves_manuscript"] = True
    overridden = work / "overridden.pdf"
    run(["python3", "scripts/build.py", "--degree", "bachelor", "--out", str(overridden)], cwd=project)
    assert "本科学生毕业论文" in compact(text(overridden))
    results["cli_overrides_saved_degree"] = True
    school_cases = (
        ("bachelor", "示例文科学院", "示例文科专业", "文学学士", "chinese"),
        ("master", "示例理工学院", "示例工科专业", "工学硕士", "numeric"),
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
        assert "生命科学学院" not in rendered and "理学硕士" not in rendered
        if style == "chinese":
            assert "一、" + compact(first_title) in rendered and "（一）" + compact(first_sections[0]) in rendered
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
                     compact("".join(node.text or "" for node in line.iter() if node.tag.endswith("word"))) == "1" + compact(first_title)]
    assert len(first_chapter) == 1 and float(first_chapter[0].attrib["xMin"]) < 140
    results["custom_json_inheritance_units_deep_merge_and_outline_spacing"] = True
    department = {"name": "Custom college test", "extends": "bachelor", "layout": {"chapter-size": "16pt"}}
    (project / "presets/department.json").write_text(json.dumps(department, ensure_ascii=False))
    listed = run(["python3", "scripts/build.py", "--list-presets"], cwd=project).stdout
    assert "department" in listed and department["name"] in listed
    run(["python3", "scripts/build.py", "--preset", "department", "--degree", "bachelor", "--out", str(work / "department.pdf")], cwd=project)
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
    guard = run(["typst", "compile", "--root", str(ROOT), "--input", "font-mode=strict", "main.typ", str(work / "unconfirmed.pdf")], success=False)
    assert guard.returncode != 0 and "Strict font mode has not been confirmed" in guard.stderr
    results["invalid_options_and_strict_guard"] = True

    fixture = r'''#import "config.typ": settings
#import "template/config.typ": resolve-config
#import "template/thesis.typ": thesis
#import "template/thesis.typ": appendix
#let c = resolve-config((..settings, degree: "DEGREE", edition: "EDITION", output: "thesis", font-mode: "preview",
  author: "PrivateAuthorSentinel", author-en: "PrivateEnglishSentinel", student-id: "PrivateIdSentinel",
  supervisor: "PrivateSupervisorSentinel", committee: ((name: "PrivateCommitteeSentinel", title: "教授", affiliation: "PrivateAffiliationSentinel"),),
  layout: (include-forms: false, heading-style: "chinese", object-numbering: "NUMBERING", show-statement-placeholder: false)))
#thesis(c, declaration: [PrivateDeclarationSentinel], acknowledgements: [PrivateAcknowledgementSentinel],
  appendices: [
    #appendix[甲][#figure(table(columns: 1, [a]), caption: [甲表]) <a> $ a = 1 $ <ae>]
    #appendix[乙][#figure(table(columns: 1, [b]), caption: [乙表]) <b> $ b = 1 $ <be>
      附录引用：@a，@b，@ae，@be。]
  ], [
  = 第一章
  bodyone\ bodytwo\ bodythree
  #figure(table(columns: 1, inset: 0pt, [tableone\ tabletwo\ tablethree]), caption: [多行表格])
  #figure(rect(width: 1cm, height: 1cm), caption: [第一图]) <first>
  $ x = 1 $ <one>
  = 第二章
  #figure(rect(width: 1cm, height: 1cm), caption: [第二图]) <second>
  $ x = 2 $ <two>
  跨章引用：@first，@second，@one，@two。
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
        expected = "跨章引用：图1.1，图2.1，式(1.1)，式(2.1)。" if numbering == "chapter" else "跨章引用：图1，图2，式(1)，式(2)。"
        assert expected in rendered
        assert "附录引用：表A1，表B1，式(A1)，式(B1)。" in rendered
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
#import "template/thesis.typ": thesis
#show: thesis.with(resolve-config((..settings, degree: "master", font-mode: "preview")))
= 纯文字章节
不包含图表的正文。
''')
    empty_pdf = work / "text-only.pdf"
    run(["typst", "compile", "--root", str(project), str(empty_source), str(empty_pdf)])
    assert "插图表" not in compact(text(empty_pdf)) and "表格清单" not in compact(text(empty_pdf))
    results["empty_figure_lists_omitted"] = True
    (work / "validation.json").write_text(json.dumps(results, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps(results, ensure_ascii=False, indent=2))
    print(f"Verification directory: {work}")


if __name__ == "__main__":
    main()
