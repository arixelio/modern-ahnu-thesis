#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Regenerate reproducible synthetic data and a vector chart using only the Python standard library."""
import csv
from pathlib import Path
from statistics import mean, stdev

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
TIMES = range(0, 13, 2)
SERIES = {
    "A": [0.05, 0.07, 0.13, 0.26, 0.40, 0.49, 0.52],
    "B": [0.05, 0.09, 0.23, 0.52, 0.78, 0.96, 1.02],
    "C": [0.05, 0.08, 0.17, 0.35, 0.54, 0.65, 0.69],
}


def generate():
    rows = []
    for condition, values in SERIES.items():
        for time, value in zip(TIMES, values):
            for replicate, offset in enumerate((-0.004, 0, 0.004), 1):
                rows.append([condition, time, replicate, f"{value + offset:.3f}"])
    with (DATA / "growth.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["condition", "time_h", "replicate", "od600_corrected"])
        writer.writerows(rows)
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" width="680" height="290" viewBox="0 0 680 290">',
             '<rect width="680" height="290" fill="white"/>',
             '<g font-family="sans-serif" font-size="12" fill="black">',
             '<text x="35" y="20">(a) Growth curves (synthetic)</text>',
             '<text x="425" y="20">(b) Final OD (mean +/- SD)</text>']
    def line(x1, y1, x2, y2, color="black", width=1):
        return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="{width}"/>'
    for left, right in [(45, 365), (440, 650)]:
        parts += [line(left, 235, right, 235), line(left, 35, left, 235)]
        for tick in range(7):
            y = 235 - tick * 30
            parts += [line(left - 4, y, left, y), f'<text x="{left-30}" y="{y+4}">{tick*0.2:.1f}</text>']
    colors = ["#222222", "#225e9b", "#a44d19"]
    for k, (condition, values) in enumerate(SERIES.items()):
        points = " ".join(f"{45+t/12*320},{235-v*150}" for t, v in zip(TIMES, values))
        parts.append(f'<polyline points="{points}" fill="none" stroke="{colors[k]}" stroke-width="2"/>')
        for t, value in zip(TIMES, values):
            parts.append(f'<circle cx="{45+t/12*320}" cy="{235-value*150}" r="3" fill="{colors[k]}"/>')
        x, y = 470 + k*70, 235 - values[-1]*150
        parts.append(f'<rect x="{x-14}" y="{y}" width="28" height="{235-y}" fill="{colors[k]}"/>')
        parts += [line(x, y-0.6, x, y+0.6), line(x-6, y-0.6, x+6, y-0.6), line(x-6, y+0.6, x+6, y+0.6),
                  f'<text x="{x-4}" y="255">{condition}</text>',
                  line(65+k*95, 55, 85+k*95, 55, colors[k], 2),
                  f'<text x="{90+k*95}" y="59">{condition}</text>']
    for time in TIMES:
        x = 45 + time/12*320
        parts += [line(x, 235, x, 239), f'<text x="{x-5}" y="255">{time}</text>']
    parts += ['<text x="170" y="278">Time (h)</text>', '<text x="505" y="278">Condition</text>',
              '<text x="3" y="18">OD600</text>', '</g></svg>']
    (DATA / "growth.svg").write_text("\n".join(parts) + "\n")
    print("Generated 63 synthetic records and growth.svg; endpoint mean ± SD:")
    for condition in SERIES:
        values = [float(r[3]) for r in rows if r[0] == condition and r[1] == 12]
        print(f"{condition}: {mean(values):.3f} ± {stdev(values):.3f}")


if __name__ == "__main__":
    generate()
