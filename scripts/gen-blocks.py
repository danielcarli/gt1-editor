#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Build src/data/blocks.json: the editor's view of the GT-1 signal chain.

For every block shown in the chain: its chain ID (value stored in the 20-byte
chain at 60 00 07 20), the on/off and type keys, and the parameters shown for
each type. Keys come from src/data/params.json (scripts/gen-params.py).

Chain IDs follow source S2 (Open GT-1 Web Editor), which matches the chain read
from the unit on 2026-12-06 (docs/protocol/gt1-address-map.md).
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARAMS = {p["key"]: p for p in json.loads((ROOT / "src/data/params.json").read_text())["params"]}
OUT = ROOT / "src/data/blocks.json"

# Chain ID -> internal name (S2). Hidden entries keep their place in the chain.
CHAIN_IDS = {
    0: "comp", 1: "send_return", 2: "preamp", 3: "preamp_b", 4: "eq", 5: "fx1", 6: "fx2",
    7: "delay", 8: "chorus", 9: "reverb", 10: "accel_fx", 11: "pedal_fx", 12: "fv", 13: "ns",
    14: "ns2", 15: "od_ds", 16: "usb", 17: "divider", 18: "channel_b", 19: "mixer",
}


def p(key, pid=None, label=None):
    """A parameter reference; the id is what the QML visuals look up."""
    if key not in PARAMS:
        sys.exit(f"unknown key {key}")
    return {"id": pid or key, "key": key, "label": label or PARAMS[key]["label"] or human(key)}  # noqa


WORDS = {"f": "F.", "back": "Back", "hz": "Hz", "khz": "kHz", "dly": "Delay", "pre": "Pre", "lowcut": "Low Cut",
         "hicut": "High Cut", "e": "E.", "mid": "Mid", "hi": "High", "thresh": "Threshold", "reso": "Reso"}


def human(suffix):
    import re
    suffix = re.sub(r"(ps|hr)(\d)", r"\1\2_", suffix)  # ps1pitch -> ps1_pitch
    suffix = re.sub(r"^(\d+)(k?hz)$", r"\1_\2", suffix)  # 31hz -> 31_hz
    out = []
    for w in filter(None, suffix.split("_")):
        out.append(w.upper() if re.fullmatch(r"(ps|hr)\d", w) else WORDS.get(w, w.capitalize()))
    return " ".join(out).replace(" Hz", " Hz").replace("Harm", "Harmony")


def label_for(key, suffix):
    import re
    label = PARAMS[key]["label"]
    if not label or label.endswith(":"):
        label = human(suffix)
    voice = re.match(r"(?:ps|hr)([12])", suffix)
    if voice and not label.startswith("Voice"):
        label = f"{voice[1]}: {label}"
    return label


def keys_with(prefix, skip=()):
    return [p(k, k[len(prefix):], label_for(k, k[len(prefix):])) for k in PARAMS
            if k.startswith(prefix) and not any(k.startswith(prefix + s) for s in skip)]


# FX1 and FX2: type name -> key stem after "fx1_" / "fx2_".
FX_TYPES = {
    "ADV.COMP": "adv_comp", "LIMITER": "limiter", "T.WAH": "t_wah", "GRAPHIC EQ": "graphic_eq",
    "PARA EQ": "parametric_eq", "TONE MODIFY": "tone_modify", "GUITAR SIM.": "guitar_sim",
    "AC GUITAR SIM": "acsim", "SLOW GEAR": "slow_gear", "OCTAVE": "octave",
    "PITCH SHIFTER": "pitch_shifter", "HARMONIST": "harmonist", "OVER TONE": "overtone",
    "FEEDBACKER": "feedbacker", "AC.PROCESSOR": "ac_processor", "PHASER": "phaser",
    "FLANGER": "flanger", "TREMOLO": "tremolo", "ROTARY": "rotary", "UNI-V": "uni_v",
    "VIBRATO": "vibrato", "CHORUS": "chorus", "SUB DELAY": "sub_delay",
}
# Per-key scale degree targets of the harmonist (user scale) are left out.
HARMONIST_KEEP = ("voice", "hr1harm", "hr1pre_dly", "hr1level", "hr2harm", "hr2pre_dly", "hr2level", "hr1f_back", "direct_mix")


def fx_block(n):
    types = {}
    for name, stem in FX_TYPES.items():
        prefix = f"fx{n}_{stem}_"
        if n == 2 and stem == "overtone":
            prefix = "prm_fx2_overtone_"
        params = keys_with(prefix, skip=("2_",) if stem == "rotary" else ())
        if stem == "rotary":
            params = [x for x in params if not x["key"].startswith(f"fx{n}_rotary2")]
        if stem == "harmonist":
            params = [x for x in params if x["id"] in HARMONIST_KEEP]
        types[name] = params
    return {"on": f"fx{n}_on_off", "type": f"fx{n}_fx_type", "types": types}


BLOCKS = [
    {"id": "comp", "title": "COMP", "label": "Compressor", "visual": "stomp",
     "on": "comp_on_off", "type": "comp_type",
     "params": [p("comp_sustain", "sustain", "Sustain"), p("comp_attack", "attack", "Attack"),
                p("comp_tone", "tone", "Tone"), p("comp_level", "level", "Level")]},
    {"id": "pedal_fx", "title": "WAH", "label": "Pedal FX", "visual": "stomp",
     "on": "pedal_fx_on_off", "type": "pedal_fx_wah_type",
     "params": [p("pedal_fx_wah_position", "position", "Pedal"), p("pedal_fx_wah_pedal_min", "min", "Pedal Min"),
                p("pedal_fx_wah_pedal_max", "max", "Pedal Max"), p("pedal_fx_wah_effect_level", "level", "Effect"),
                p("pedal_fx_wah_direct_mix", "direct", "Direct")],
     "types": {"Pedal Bend": [p("pedal_fx_pedal_bend_pitch", "pitch", "Pitch"),
                              p("pedal_fx_pedal_bend_position", "position", "Pedal"),
                              p("pedal_fx_pedal_bend_effect_level", "level", "Effect"),
                              p("pedal_fx_pedal_bend_direct_mix", "direct", "Direct")]}},
    {"id": "od_ds", "title": "OD/DS", "label": "Overdrive / Distortion", "visual": "stomp",
     "on": "od_ds_on_off", "type": "od_ds_type",
     "params": [p("od_ds_drive", "drive", "Drive"), p("od_ds_tone", "tone", "Tone"),
                p("od_ds_bottom", "bottom", "Bottom"), p("od_ds_effect_level", "level", "Level"),
                p("od_ds_direct_mix", "direct", "Direct")]},
    {"id": "preamp", "title": "PREAMP", "label": "Preamp", "visual": "amp",
     "on": "preamp_a_on_off", "type": "preamp_a_type",
     "params": [p("preamp_a_gain", "gain", "Gain"), p("preamp_a_bass", "bass", "Bass"),
                p("preamp_a_middle", "middle", "Middle"), p("preamp_a_treble", "treble", "Treble"),
                p("preamp_a_presence", "presence", "Presence"), p("preamp_a_level", "level", "Level"),
                p("preamp_a_t_comp", "tComp", "T-Comp"), p("preamp_a_gain_sw", "gainSw", "Gain SW"),
                p("preamp_a_bright", "bright", "Bright"), p("preamp_a_sp_type", "speaker", "Speaker")]},
    {"id": "ns", "title": "NS", "label": "Noise Suppressor", "visual": "gate",
     "on": "ns1_on_off",
     "params": [p("ns1_threshold", "threshold", "Threshold"), p("ns1_release", "release", "Release"),
                p("ns1_detect", "detect", "Detect")]},
    {"id": "fx1", "title": "FX 1", "label": "FX 1", "visual": "stomp", **fx_block(1)},
    {"id": "eq", "title": "EQ", "label": "Equalizer", "visual": "eq",
     "on": "eq_on_off",
     "params": [p("eq_low_gain", "low", "Low"), p("eq_low_mid_gain", "lowMid", "Lo-Mid"),
                p("eq_high_mid_gain", "highMid", "Hi-Mid"), p("eq_high_gain", "high", "High"),
                p("eq_level", "level", "Level"), p("eq_low_cut", "lowCut", "Low Cut"),
                p("eq_low_mid_freq", "lowMidFreq", "Lo-Mid Freq"), p("eq_low_mid_q", "lowMidQ", "Lo-Mid Q"),
                p("eq_high_mid_freq", "highMidFreq", "Hi-Mid Freq"), p("eq_high_mid_q", "highMidQ", "Hi-Mid Q"),
                p("eq_high_cut", "highCut", "High Cut")]},
    {"id": "fx2", "title": "FX 2", "label": "FX 2", "visual": "stomp", **fx_block(2)},
    {"id": "delay", "title": "DELAY", "label": "Delay", "visual": "tape",
     "on": "delay_on_off", "type": "delay_type",
     "params": [p("delay_delay_time", "time", "Time"), p("delay_f_back", "feedback", "Feedback"),
                p("delay_effect_level", "level", "E. Level"), p("delay_direct_mix", "direct", "Direct"),
                p("delay_high_cut", "highCut", "High Cut")],
     "types": {"Modulate": [p("delay_delay_time", "time", "Time"), p("delay_f_back", "feedback", "Feedback"),
                            p("delay_mod_rate", "rate", "Mod Rate"), p("delay_mod_depth", "depth", "Mod Depth"),
                            p("delay_effect_level", "level", "E. Level"), p("delay_direct_mix", "direct", "Direct"),
                            p("delay_high_cut", "highCut", "High Cut")],
               "Tera Echo": [p("dly_teraecho_time", "time", "Time"), p("dly_teraecho_feedback", "feedback", "Feedback"),
                             p("dly_teraecho_tone", "tone", "Tone"), p("dly_teraecho_effect_level", "level", "E. Level"),
                             p("dly_teraecho_direct_level", "direct", "Direct"), p("dly_teraecho_hold", "hold", "Hold")]}},
    {"id": "chorus", "title": "CHORUS", "label": "Chorus", "visual": "stomp",
     "on": "chorus_on_off", "type": "chorus_mode",
     "params": [p("chorus_rate", "rate", "Rate"), p("chorus_depth", "depth", "Depth"),
                p("chorus_pre_delay", "preDelay", "Pre Delay"), p("chorus_effect_level", "level", "E. Level"),
                p("chorus_direct_level", "direct", "Direct"), p("chorus_low_cut", "lowCut", "Low Cut"),
                p("chorus_high_cut", "highCut", "High Cut")]},
    {"id": "fv", "title": "VOLUME", "label": "Foot Volume", "visual": "volume",
     "params": [p("foot_volume_level", "volume", "Volume")]},
    {"id": "reverb", "title": "REVERB", "label": "Reverb", "visual": "reverb",
     "on": "reverb_on_off", "type": "reverb_type",
     "params": [p("reverb_time", "time", "Time"), p("reverb_pre_delay", "preDelay", "Pre Delay"),
                p("reverb_density", "density", "Density"), p("reverb_effect_level", "level", "E. Level"),
                p("reverb_direct_mix", "direct", "Direct"), p("reverb_low_cut", "lowCut", "Low Cut"),
                p("reverb_high_cut", "highCut", "High Cut")],
     "types": {"Spring": [p("reverb_time", "time", "Time"), p("reverb_pre_delay", "preDelay", "Pre Delay"),
                          p("reverb_spring_sens", "sens", "Spring Sens"), p("reverb_effect_level", "level", "E. Level"),
                          p("reverb_direct_mix", "direct", "Direct"), p("reverb_low_cut", "lowCut", "Low Cut"),
                          p("reverb_high_cut", "highCut", "High Cut")]}},
    {"id": "accel_fx", "title": "ACCEL", "label": "Accel FX", "visual": "stomp",
     "type": "accel_fx_type",
     "types": {name: keys_with(f"accel_fx_{stem}_") for name, stem in {
         "S-Bend": "s_bend", "Laser Beam": "laser_beam", "Ring Mod": "ring_mod",
         "Twist": "twist", "Warp": "warp", "FeedBacker": "feedbacker"}.items()}},
]


def main():
    by_name = {v: k for k, v in CHAIN_IDS.items()}
    for b in BLOCKS:
        b["chainId"] = by_name[b["id"]]
        for t, ps in b.get("types", {}).items():
            if not ps:
                sys.exit(f"{b['id']} {t}: no parameters")
    OUT.write_text(json.dumps({"chainIds": {str(k): v for k, v in CHAIN_IDS.items()}, "blocks": BLOCKS},
                              ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"{len(BLOCKS)} blocks -> {OUT.relative_to(ROOT)}", file=sys.stderr)


if __name__ == "__main__":
    main()
