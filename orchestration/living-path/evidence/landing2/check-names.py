"""Compares every name in NAMES.md with the web and landing locale files. --apply fixes them."""
import json, re, sys, pathlib

rows = {}
for line in open("orchestration/living-path/NAMES.md", encoding="utf-8"):
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    if len(cells) == 4 and re.fullmatch(r"[A-Z][A-Z0-9_]+", cells[0]):
        rows[cells[0]] = dict(zip(("en", "ar", "de"), cells[1:]))

WORLDS = ["VALLEY", "STARS", "GARDEN", "SEA", "SUMMIT"]
CARDS = {"MASHALLAH": "mashallah", "PROUD": "proud", "KEEP_GOING": "keepGoing", "WELL_DONE": "wellDone", "DUA": "dua"}
BADGES = [c for c in rows if c not in WORLDS and c not in CARDS]

def targets(lang):
    """(file, key path, code) for every place a name lives."""
    journey = f"frontend/src/i18n/locales/journey-{lang}.json"
    family = f"frontend/src/i18n/locales/family-{lang}.json"
    landing = f"landing/src/i18n/locales/{lang}.json"
    out = [(journey, ("badges", "names", c), c) for c in BADGES]
    out += [(journey, ("worlds", "names", c), c) for c in WORLDS]
    out += [(journey, ("encouragement", "codes", c), c) for c in CARDS]
    out += [(family, ("encourage", "cards", c), c) for c in CARDS]
    shown = json.load(open(landing, encoding="utf-8"))["treasures"]["items"]
    out += [(landing, ("treasures", "items", c, "name"), c) for c in shown]
    out += [(landing, ("worlds", c, "name"), c) for c in WORLDS]
    out += [(landing, ("parents", "send", "cards", k), c) for c, k in CARDS.items()]
    return out

apply = "--apply" in sys.argv
checked, differences, files = 0, 0, {}
for lang in ("en", "ar", "de"):
    for path, keys, code in targets(lang):
        if path not in files:
            text = pathlib.Path(path).read_text(encoding="utf-8")
            data = json.loads(text)
            files[path] = [data, text, False]
        node = files[path][0]
        for key in keys[:-1]:
            node = node[key]
        checked += 1
        if node.get(keys[-1]) != rows[code][lang]:
            differences += 1
            print(f"{path} {'.'.join(keys)}: {node.get(keys[-1])!r} -> {rows[code][lang]!r}")
            if apply:
                node[keys[-1]] = rows[code][lang]
                files[path][2] = True
if apply:
    for path, (data, text, changed) in files.items():
        if changed:
            dumped = json.dumps(data, ensure_ascii=False, indent=2) + ("\n" if text.endswith("\n") else "")
            pathlib.Path(path).write_text(dumped, encoding="utf-8")
print(f"{len(rows)} names, {checked} places checked, {differences} differences" + (" (applied)" if apply else ""))
