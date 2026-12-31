#!/usr/bin/env python3
"""« Avis de recherche » : les niveaux, écrits dans levels_1.py et levels_2.py (français ¦ anglais),
compilés dans CaseLibrary/Resources/Search/search.json et SearchEn/search.json.

    python3 scripts/search/gen_search.py            # écrit les deux fichiers
    python3 scripts/search/gen_search.py --blind    # les niveaux sans la réponse, pour les résoudre

### id | secteur | relevés autorisés | réponse
Nom | âge ; seen, story, river, rail, end
P lieu | genre | x y | nom | note
T relevé | genre | lieux exclus | source | texte | pourquoi | zone x y r   (« ! » après le genre : il se trompe)
"""
import re, json, sys, random
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from levels_1 import LEVELS as A
from levels_2 import LEVELS as B
RES = Path(__file__).resolve().parents[2] / "ScreenshotKit/Sources/CaseLibrary/Resources"


def side(text, english):
    parts = [p.strip() for p in text.split("¦")]
    # NBSP: « 16 h 47 » never breaks between two lines.
    return re.sub(r"(\d) h\b(?: (\d))?", lambda m: f"{m[1]}\u00a0h" + (f"\u00a0{m[2]}" if m[2] else ""), parts[1] if english and len(parts) > 1 else parts[0])


def curve(text):
    v = [float(x) for x in text.split()]
    return [{"x": v[i], "y": v[i + 1]} for i in range(0, len(v), 2)]


def build(english):
    levels = []
    for block in (A + B).split("###")[1:]:
        lines = [l.strip() for l in block.strip().splitlines() if l.strip()]
        ident, sector, budget, answer = [x.strip() for x in lines[0].split("|")]
        name, age = lines[1].rsplit("|", 1)
        level = {"id": ident, "sector": int(sector), "name": side(name, english), "age": int(age), "budget": int(budget),
                 "answer": answer, "places": [], "traces": []}
        for line in lines[2:]:
            if line[:2] == "P ":
                i, kind, xy, title, note = [x.strip() for x in line[2:].split("|")]
                x, y = map(float, xy.split())
                level["places"].append({"id": i, "name": side(title, english), "kind": kind, "note": side(note, english), "x": x, "y": y})
            elif line[:2] == "T ":
                r = [x.strip() for x in line[2:].split("|")]
                kind = r[1].rstrip("! ")
                trace = {"id": r[0], "kind": {"note": "photo", "mail": "message"}.get(kind, kind), "source": side(r[3], english), "text": side(r[4], english),
                         "rulesOut": r[2].split(), "why": side(r[5], english)}
                if r[1].endswith("!"): trace["mistaken"] = True
                if len(r) > 6 and r[6].startswith("zone"): trace["zone"] = dict(zip("xyr", map(float, r[6].split()[1:])))
                level["traces"].append(trace)
            else:
                key, value = line.split(":", 1)
                if key in ("river", "rail"): level[key] = curve(value)
                else: level[{"seen": "lastSeen", "story": "story", "end": "ending"}[key]] = side(value, english)
        random.Random(ident).shuffle(level["traces"])
        levels.append(level)
    return {"schema": 1, "levels": levels}


if __name__ == "__main__":
    if "--blind" in sys.argv:
        for l in build(False)["levels"]:
            print(f"\n== {l['id']} {l['name']}, {l['age']} ans · {l['budget']} relevés\n{l['lastSeen']} {l['story']}")
            for p in l["places"]: print(f"  [{p['id']}] {p['name']} — {p['note']} ({p['x']},{p['y']})")
            for t in l["traces"]: print(f"  <{t['kind']}> {t['source']} : {t['text']}" + (f" zone {t['zone']}" if "zone" in t else ""))
    else:
        for folder, english in (("Search", False), ("SearchEn", True)):
            (RES / folder).mkdir(exist_ok=True)
            (RES / folder / "search.json").write_text(json.dumps(build(english), ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(len(build(False)["levels"]), "niveaux")
