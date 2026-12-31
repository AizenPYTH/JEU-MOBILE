#!/usr/bin/env python3
"""Writes the design sheets of the cases of the 2.0 (docs/game_design/case_015.md … 024) and of the ALIBI
checks 004 to 010 (docs/game_modes/ALIBI_CASES.md, between the two marks), from the case files themselves:
the sheets cannot say anything else than the game. Run again after a change: `python3 scripts/docs_cases.py`."""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
CASES = ROOT / "ScreenshotKit/Sources/CaseLibrary/Resources/Cases"
WEIGHT = {"key": "clé", "supporting": "complémentaire", "falseLead": "fausse piste"}

# What the case asks that no other one does.
NEW = {
    15: "un pigeon voyageur rentre toujours chez lui : l'horloge du pigeonnier l'a noté, entre deux vols.",
    16: "la voiture retient qui la conduit : la position du siège et la clé utilisée.",
    17: "toute la salle a vu quelqu'un saluer, mais pas la bonne personne : l'heure de tout le monde vient d'une seule bouche.",
    18: "un direct a toujours quelques secondes de retard : qui réagit avant l'image est dans la pièce.",
    19: "une péniche ne se cache pas, elle s'abrite : les écluses et le niveau de l'eau disent où.",
    20: "quatre copies presque pareilles : une virgule différente dans chacune dit laquelle est sortie.",
    21: "pendant une éclipse, la lumière entre les feuilles dessine le soleil : l'ombre donne l'heure de la photo.",
    22: "un papier daté d'avant le changement de nom de la rue ; et un faux fabriqué pour être découvert.",
    23: "une cloche qui sonne deux fois la même heure ne se trouve pas partout : le son dit le village.",
    24: "le téléphone est celui de Lacaze : les réflexes des vingt-trois autres affaires servent, et la plus ancienne se rouvre.",
}

def load(name): return json.loads((CASES / f"{name}.json").read_text(encoding="utf-8"))
def quoted(ids): return ", ".join(f"`{i}`" for i in ids)

def case(n):
    d = load(f"case_{n:03d}"); s = d["solution"]
    owner = next(c for v in d["devices"] for c in v["contacts"] if c.get("isOwner"))
    names = {c["id"]: c["name"] for v in d["devices"] for c in v["contacts"]}
    who = lambda x: names.get(x["contact"], x["contact"])
    o = [f"# Affaire #{n:03d} — « {d['title']} »", "",
         f"{d['tagline']} Téléphone de {owner['name']}, remis le {d['phoneStartTime']}. Difficulté {d['difficulty']}/5.", "",
         "## Solution", "",
         f"**Responsable : {next(who(x) for x in d['suspects'] if x['id'] == s['culprit'])}.** {s['headline']} {s['summary']}", ""]
    for line in s["story"]: o += [line, ""]
    if n in NEW: o += [f"**Mécanisme neuf** : {NEW[n]}", ""]
    o += ["## Chronologie", "", "| Moment | Fait | Pièce |", "|---|---|---|"]
    o += [f"| {r['at']} | {r['text']} | {'`' + r['evidence'] + '`' if r.get('evidence') else '—'} |" for r in s["reveal"]]
    o += ["", "## Suspects", "", "| | Piège | Ce qui disculpe |", "|---|---|---|"]
    for x in d["suspects"]:
        o.append(f"| **{who(x)}**, {x['role']} | — | — |" if x["id"] == s["culprit"]
                 else f"| {who(x)}, {x['role']} | {x.get('trap', '—')} | {x.get('alibi', '—')} |")
    o += ["", f"**Chemin minimal** : {quoted(d['minimalPath'])}.", "**Preuves clés** :"]
    o += [f"- `{e['id']}` « {e['title']} » : {e['meaning']}" for e in d["evidence"] if e["importance"] == "key"]
    r = d["relative"]
    o += ["", f"**Proche** : {r['name']}, {r['relation']}."]
    (ROOT / f"docs/game_design/case_{n:03d}.md").write_text("\n".join(o) + "\n", encoding="utf-8")

def alibi(n):
    d = load(f"alibi_{n:03d}"); s = d["solution"]; c = d["claim"]; x = d["suspects"][0]
    owner = next(k for v in d["devices"] for k in v["contacts"] if k.get("isOwner"))
    o = [f"## ALIBI #{n:03d} — « {d['title']} » · {d['difficulty']}/5 · **ALIBI {'CONFIRMÉ' if s['alibiHolds'] else 'CONTREDIT'}**", "",
         f"- **Personne** : {owner['name']}, {x['age']} ans, {x['role']}.",
         f"- **Déclaration** : {c['statement']} ({c['place']}, {c['from'][-5:]} → {c['to'][-5:]}).",
         f"- **Parcours minimal** : {quoted(d['minimalPath'])}.", "",
         "| Preuve | Importance | Ce qu'elle montre |", "|---|---|---|"]
    o += [f"| `{e['id']}` {e['title']} | {WEIGHT.get(e['importance'], e['importance'])} | {e['meaning']} |" for e in d["evidence"]]
    o += ["", f"- **Ce qui s'est passé** : {x['verdict']}", f"- **Le piège** : {x['trap']}", ""]
    return o

for n in range(15, 25): case(n)
path = ROOT / "docs/game_modes/ALIBI_CASES.md"
text = path.read_text(encoding="utf-8")
A, B = "<!-- 004-010: scripts/docs_cases.py -->", "<!-- /004-010 -->"
block = "\n".join([A, ""] + [l for n in range(4, 11) for l in alibi(n)] + [B])
if A in text: text = text[:text.index(A)] + block + text[text.index(B) + len(B):]
else: text = text.replace("\n---\n\n## Écrire une nouvelle", "\n" + block + "\n\n---\n\n## Écrire une nouvelle", 1)
path.write_text(text.replace("# Mode ALIBI — les trois affaires de lancement", "# Mode ALIBI — les dix vérifications"), encoding="utf-8")
