"""Prépare le .zip pour un site de jeux comme itch.io : python3 emballer.py sortie.zip [adresse de la page du jeu]
L'adresse sert au bouton « Envoyer ce défi » ; sans elle, le bouton n'apparaît pas."""
import json, pathlib, re, sys, zipfile
R = pathlib.Path(__file__).parent
h = (R / "index.html").read_text()
h = re.sub(r'<(meta (property="og|name="twitter)|link rel="canonical")[^>]*>\n', "", h).replace("../logo.jpg", "logo.jpg")
h = h.replace('<script src="histoire.js">', "<script>window.PORTAIL = " + json.dumps({"lien": sys.argv[2] if len(sys.argv) > 2 else ""}) + '</script>\n<script src="histoire.js">')
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("index.html", h)
    z.writestr("jeu.js", (R / "jeu.js").read_text().replace("../logo.jpg", "logo.jpg"))
    for f in ["jeu.css", "histoire.js"]: z.write(R / f, f)
    z.write(R.parent / "logo.jpg", "logo.jpg")
    for d in ["img", "son", "police"]:
        for f in sorted((R / d).iterdir()):
            if f.name != "partage.jpg": z.write(f, f"{d}/{f.name}")
