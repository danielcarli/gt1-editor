#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build src/data/params.json from the parameter tables in
docs/protocol/research/gt1-map-draft.md (section 6).

Each parameter becomes:
  key       TSL key (export column, else import column)
  addr      address in the temporary patch, 8 hex digits
  size      1, or 2 for hi/lo pairs (value = hi*128 + lo)
  min, max  raw range
  seg       linear display segments [rawLo, rawHi, dispLo, dispHi, decimals, unit]
  names     raw value -> display name, for enums and special values
  ascii     true for patch name characters
  conf      confidence tag from the draft (M-A, M-A*, M, ...)

Only facts are taken from the draft; the draft cites its sources.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFT = ROOT / "docs/protocol/research/gt1-map-draft.md"
OUT = ROOT / "src/data/params.json"

ROW = re.compile(r"^\| `(60 00 [0-9A-F]{2} [0-9A-F]{2})` \|")
KEY = re.compile(r"`([a-z][a-z0-9_]+)`")
RANGE = re.compile(r"^([0-9A-F]{2})\.\.([0-9A-F]{2}) → ([-+]?[\d.]+)\.\.([-+]?[\d.]+)\s*(.*)$")
NAME = re.compile(r"^([0-9A-F]{2})=(.+)$")
TWO = re.compile(r"\(([0-9A-F]{2}),([0-9A-F]{2})\)\.\.\(([0-9A-F]{2}),([0-9A-F]{2})\) → ([-+]?[\d.]+)\.\.([-+]?[\d.]+)\s*([^;]*)")
SPECIAL = re.compile(r"([0-9A-F]{2}) ([0-9A-F]{2})=([^;,]+)")


# The S1 TSL export is off by one for the FX2 phaser (draft section 8, item 5):
# key the rows by their midi.xml labels instead.
KEY_BY_ADDR = {
    "60000500": None,
    "60000501": "fx2_phaser_type",
    "60000502": "fx2_phaser_rate",
    "60000503": "fx2_phaser_depth",
    "60000504": "fx2_phaser_manual",
    "60000505": "fx2_phaser_reso",
    "60000506": "fx2_phaser_step_rate",
    "60000507": "fx2_phaser_effect_level",
    "60000508": "fx2_phaser_direct_mix",
}


def decimals(*texts):
    return max((len(t.split(".")[1]) if "." in t else 0) for t in texts)


def parse_values(text):
    p = {"seg": [], "names": {}}
    if text.startswith("ASCII"):
        lo, hi = re.findall(r"[0-9A-F]{2}", text)[:2]
        p.update(size=1, min=int(lo, 16), max=int(hi, 16), ascii=True)
        return p
    if text.startswith("2 bytes"):
        p["size"] = 2
        m = TWO.search(text)
        if not m:
            return None  # assign targets: list kept elsewhere
        rlo = int(m[1], 16) * 128 + int(m[2], 16)
        rhi = int(m[3], 16) * 128 + int(m[4], 16)
        p["seg"].append([rlo, rhi, float(m[5]), float(m[6]), decimals(m[5], m[6]), m[7].strip()])
        for s in SPECIAL.finditer(text.split("especiais:")[1] if "especiais:" in text else ""):
            p["names"][int(s[1], 16) * 128 + int(s[2], 16)] = s[3].strip()
        raws = [rlo, rhi] + list(p["names"])
        p["min"], p["max"] = min(raws), max(raws)
        return p
    p["size"] = 1
    raws = []
    for part in text.split("; "):
        part = part.strip()
        if m := RANGE.match(part):
            lo, hi = int(m[1], 16), int(m[2], 16)
            p["seg"].append([lo, hi, float(m[3]), float(m[4]), decimals(m[3], m[4]), m[5].strip()])
            raws += [lo, hi]
        elif m := NAME.match(part):
            raw = int(m[1], 16)
            # "64=100" after a range is a duplicate label, not a new value.
            if not any(s[0] <= raw <= s[1] for s in p["seg"]):
                p["names"][raw] = m[2].strip()
            raws.append(raw)
        else:
            return None
    if not raws:
        return None
    p["min"], p["max"] = min(raws), max(raws)
    return p


def main():
    params = []
    seen = set()
    for line in DRAFT.read_text(encoding="utf-8").splitlines():
        m = ROW.match(line)
        if not m:
            continue
        cols = [c.strip() for c in line.split(" | ")]
        if len(cols) < 7:
            continue
        label, values, export, imp, conf = cols[2], cols[3], cols[4], cols[5], cols[6].strip(" |")
        addr = m[1].replace(" ", "")
        if addr in KEY_BY_ADDR:
            key = KEY_BY_ADDR[addr]
            if key is None:
                continue
        else:
            keys = KEY.findall(export) or KEY.findall(imp)
            if not keys:
                continue
            key = keys[0]
        if key in seen:
            continue
        parsed = parse_values(values)
        if parsed is None:
            if key.endswith("_l") or key.endswith("_h"):
                continue  # low/high byte of a pair, covered by the base key
            parsed = {"size": 1, "min": 0, "max": 127, "seg": [], "names": {}}
        seen.add(key)
        parsed["names"] = {str(k): v for k, v in sorted(parsed["names"].items())}
        params.append({
            "key": key,
            "addr": addr,
            "label": label.split(" / ")[-1] if " / " in label else "",
            "conf": conf,
            **parsed,
        })
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"source": "docs/protocol/research/gt1-map-draft.md", "params": params},
                              ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"{len(params)} parameters -> {OUT.relative_to(ROOT)}", file=sys.stderr)


if __name__ == "__main__":
    main()
