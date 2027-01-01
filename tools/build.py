#!/usr/bin/env python3
"""Check and zip the datapacks.  Usage: python3 tools/build.py [pack ...]   (default: all)

Needs: pip install mecha beet
Macro lines ($...) are filled with sample values, and the two command types that come from
mods are swapped for vanilla ones, because mecha only knows vanilla syntax. Those two are
therefore NOT checked: `worlds ...` and `execute if|unless permission ...`.
"""
import json, re, shutil, subprocess, sys, tempfile, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Add a sample here whenever a new $(argument) is introduced.
SAMPLES = {
    "name": "plots", "world": "minecraft:plots", "resume": "yes", "reason": "you died",
    "from": "survival", "to": "plots", "id": "3", "dim": "minecraft:the_nether",
    "msg": "You are already in plots.", "color": "yellow",
    "x": "1.5", "y": "64.0", "z": "-3.25", "yaw": "90.0", "pitch": "1.5",
    "objective": "deaths",
}


def version_of(pack):
    text = json.loads((pack / "pack.mcmeta").read_text())["pack"]["description"]
    m = re.search(r"(\S+) v(\d+\.\d+\.\d+) for Minecraft (\S+)", text)
    if not m:
        sys.exit(f"{pack.name}: description needs '<Name> vX.Y.Z for Minecraft N'")
    load = (pack / "data" / pack.name / "function" / "load.mcfunction").read_text()
    if f"{m[1]} v{m[2]} for Minecraft {m[3]}" not in load.splitlines()[0]:
        sys.exit(f"{pack.name}: version in load.mcfunction line 1 differs from pack.mcmeta")
    # The version is also printed in chat and named by the self-test, so no copy may go stale.
    for f in sorted(pack.rglob("*")):
        if not f.is_file() or f.suffix not in (".mcfunction", ".mcmeta", ".json"):
            continue
        for found in set(re.findall(r"v(\d+\.\d+\.\d+)", f.read_text())):
            if found != m[2]:
                sys.exit(f"{pack.name}: {f.relative_to(pack)} says v{found}, pack.mcmeta says v{m[2]}")
    return m[1], m[2], m[3]


def check(pack):
    problems = []
    with tempfile.TemporaryDirectory() as tmp:
        copy = Path(tmp) / pack.name
        shutil.copytree(pack, copy)
        for path in copy.rglob("*.mcfunction"):
            out = []
            for n, line in enumerate(path.read_text().splitlines(), 1):
                where = f"{path.relative_to(copy)}:{n}"
                if line.startswith("$"):
                    if "$(" not in line:
                        problems.append(f"{where}: starts with $ but has no $(argument)")
                    for key in set(re.findall(r"\$\((\w+)\)", line)) - SAMPLES.keys():
                        problems.append(f"{where}: add '{key}' to SAMPLES")
                    line = re.sub(r"\$\((\w+)\)", lambda m: SAMPLES.get(m[1], "x"), line[1:])
                elif "$(" in line and not line.startswith("#"):
                    problems.append(f"{where}: uses $(argument) but does not start with $")
                line = re.sub(r"(^|run )worlds .*", r"\1say worlds", line)
                line = re.sub(r"(if|unless) permission @s \S+", r"\1 entity @s", line)
                out.append(line)
            path.write_text("\n".join(out) + "\n")
        runner = Path(__file__).resolve().parent / "run_mecha.py"
        r = subprocess.run([sys.executable, str(runner)], cwd=copy, capture_output=True, text=True)
        log = r.stdout + r.stderr
        if r.returncode or "Done!" not in log or re.search(r"\berror\b", log, re.I):
            problems.append(log.strip())
    return problems


def main():
    names = sys.argv[1:] or sorted(p.name for p in (ROOT / "packs").iterdir() if p.is_dir())
    (ROOT / "dist").mkdir(exist_ok=True)
    failed = False
    for name in names:
        pack = ROOT / "packs" / name
        title, version, mc = version_of(pack)
        problems = check(pack)
        if problems:
            failed = True
            print(f"FAILED {name}\n  " + "\n  ".join(problems))
            continue
        target = ROOT / "dist" / f"{title}-v{version}-mc{mc}.zip"
        licence = ROOT / "LICENSE"
        if not licence.is_file():
            sys.exit("LICENSE is missing; the GPL needs a copy inside every distributed zip")
        with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
            for f in sorted(pack.rglob("*")):
                if f.is_file():
                    z.write(f, f.relative_to(pack).as_posix())  # pack.mcmeta must sit at the zip root
            z.write(licence, "LICENSE")  # the GPL requires it to travel with the pack
        print(f"ok {target.relative_to(ROOT)}")
    sys.exit(failed)


if __name__ == "__main__":
    main()
