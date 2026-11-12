"""Generate PrusaSlicer filament profiles from specs.py.

    python gen.py              dry run: print a summary of every profile
    python gen.py --write      write filament/*.ini

Copy the result into PrusaSlicer with sync.ps1 (Windows) or sync.sh (macOS/Linux).

Parents are resolved from the PrusaResearch vendor bundle in your PrusaSlicer
data dir (override with --vendor PATH). Each generated file carries the full
key set so it doesn't depend on PrusaSlicer's preset-loading behavior.
"""
import os, re, sys
from specs import MATERIALS, PRUSAMENT

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "filament")
DATADIR = os.path.join(os.environ.get("APPDATA", os.path.expanduser("~/.config")), "PrusaSlicer")
BS = chr(92)

def arg(flag, default):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else default

VENDOR = arg("--vendor", os.path.join(DATADIR, "vendor", "PrusaResearch.ini"))

# --- vendor bundle + inheritance -------------------------------------------
secs, cur = {}, None
for line in open(VENDOR, encoding="utf-8"):
    line = line.rstrip("\r\n")
    m = re.match(r"^\[filament:(.+)\]$", line)
    if m: cur = secs.setdefault(m.group(1), {}); continue
    if line.startswith("["): cur = None; continue
    if cur is None or line.startswith(("#", ";")) or " = " not in line: continue
    k, v = line.split(" = ", 1); cur[k.strip()] = v

def resolve(name):
    # inherits = A; B  -> apply A, then B, then the section's own keys
    s = secs[name]; out = {}
    for p in [x.strip() for x in s.get("inherits", "").split(";") if x.strip()]:
        out.update(resolve(p))
    out.update({k: v for k, v in s.items() if k != "inherits"})
    return out

# --- key template + PrusaSlicer defaults -----------------------------------
TEMPLATE_KEYS = [l.split(" = ", 1)[0] for l in open(os.path.join(HERE, "data", "template_keys.ini"), encoding="utf-8")
                 if " = " in l and not l.startswith("#")]
DEFAULTS = {}  # from `prusa-slicer-console --datadir <empty> --save defaults.ini`
for l in open(os.path.join(HERE, "data", "defaults.ini"), encoding="utf-8"):
    if " = " in l and not l.startswith("#"):
        k, v = l.rstrip("\r\n").split(" = ", 1); DEFAULTS[k] = v
NIL_KEYS = {k for k in TEMPLATE_KEYS if k.startswith(("filament_retract", "filament_travel", "filament_deretract", "filament_wipe", "filament_seam"))}
EMPTY_KEYS = {"compatible_printers", "compatible_prints", "compatible_prints_condition", "filament_vendor"}

MK = "printer_model=~/(MK4|MK4IS|MK4ISMMU3|MK3.9|MK3.9MMU3)/"
VARIANTS = {
    "HF0.4": ("@HF0.4", f"{MK} and nozzle_diameter[0]==0.4 and nozzle_high_flow[0]"),
    "0.4": ("@MK4", f"{MK} and nozzle_diameter[0]==0.4 and ! nozzle_high_flow[0]"),
    "0.6": ("@MK4 0.6", f"{MK} and nozzle_diameter[0]==0.6 and ! nozzle_high_flow[0]"),
    "HF0.6": ("@HF0.6", f"{MK} and nozzle_diameter[0]==0.6 and nozzle_high_flow[0]"),
}

def fmt(v):
    return ("%g" % v) if isinstance(v, float) else str(v)

def build(profile, parent, compat, overrides, notes=None):
    if parent not in secs: raise SystemExit(f"missing parent preset: {parent}")
    cfg = {}
    for k in TEMPLATE_KEYS:
        cfg[k] = "nil" if k in NIL_KEYS else ('""' if k == "filament_settings_id" else ("" if k in EMPTY_KEYS else DEFAULTS.get(k, "")))
    par = resolve(parent)
    extra = [k for k in par if k not in cfg and k not in ("renamed_from", "alias")]
    if extra: print(f"   ! {profile}: parent keys outside template ignored: {extra}")
    cfg.update({k: v for k, v in par.items() if k in cfg})
    cfg.update({k: fmt(v) for k, v in overrides.items()})
    cfg["inherits"] = parent
    cfg["compatible_printers_condition"] = compat
    if notes:
        # must stay on one line: a raw newline makes PrusaSlicer reject the file
        cfg["filament_notes"] = '"' + (BS + "n").join(notes).replace('"', "'") + '"'
    for k, v in cfg.items():
        assert "\n" not in v and "\r" not in v, (profile, k)
    return cfg

def jobs():
    for m in MATERIALS:
        for var, parent in m["parents"].items():
            suffix, compat = VARIANTS[var]
            if not m["mmu"]: compat += " and ! single_extruder_multi_material"
            ov = dict(filament_vendor=m["vendor"]); ov.update(m["all"]); ov.update(m["var"].get(var, {}))
            yield f'{m["name"]} {suffix}', var, parent, compat, ov, m["notes"]
    for line, parents, mmu, colors in PRUSAMENT:
        for cname, hexv, cost in colors:
            for var, parent in parents.items():
                suffix, compat = VARIANTS[var]
                if not mmu: compat += " and ! single_extruder_multi_material"
                ov = dict(filament_colour=hexv)
                if cost is not None: ov["filament_cost"] = cost
                yield f"{line} {cname} {suffix}", var, parent, compat, ov, None

def main():
    write = "--write" in sys.argv
    built = []
    for name, var, parent, compat, ov, notes in jobs():
        cfg = build(name, parent, compat, ov, notes)
        built.append((name, cfg))
        print(f"{name:52} T={cfg['first_layer_temperature']}/{cfg['temperature']:>3} bed={cfg['first_layer_bed_temperature']}/{cfg['bed_temperature']:>3} "
              f"MVS={cfg['filament_max_volumetric_speed']:>4} fan={cfg['min_fan_speed']}-{cfg['max_fan_speed']} EM={cfg['extrusion_multiplier']} "
              f"abr={cfg['filament_abrasive']} sol={cfg['filament_soluble']} $={cfg['filament_cost']} "
              f"mmu={'no' if 'single_extruder' in compat else 'yes'} <- {parent}")
    names = [n for n, _ in built]
    assert len(names) == len(set(names)), "duplicate profile names"
    clash = [n for n in names if n in secs]  # a user preset named like a system preset is silently shadowed
    assert not clash, f"names clash with Prusa system presets: {clash}"
    print(f"\n{len(built)} profiles")
    if not write: return
    os.makedirs(OUT, exist_ok=True)
    for name, cfg in built:
        lines = [f"# Generated by gen.py from specs.py (parent: {cfg['inherits']})"]
        lines += [f"{k} = {cfg[k]}" for k in TEMPLATE_KEYS]
        open(os.path.join(OUT, name + ".ini"), "w", encoding="utf-8", newline="\r\n").write("\n".join(lines) + "\n")
    print(f"wrote {len(built)} files to {OUT}")

if __name__ == "__main__":
    main()
