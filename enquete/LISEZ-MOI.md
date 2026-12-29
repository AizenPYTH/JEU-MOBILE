# Mini-enquête dans le navigateur

« L'un d'eux a menti » : on fouille un téléphone 4 minutes, on dit qui ment, puis la page présente l'appli.

- `histoire.js` : l'histoire (que des données). `jeu.js` : le jeu. `jeu.css` : l'apparence. Aucun outil, aucun serveur, aucune mesure d'audience.
- Les textes ne disent jamais si quelqu'un est un homme ou une femme : on peut y mettre n'importe quels prénoms (`{a}`, `{d:a}` = « de Sacha » ou « d'Alix »).
- Lien avec des prénoms : `#d=…`. Les prénoms restent dans le lien (partie après `#`, jamais envoyée au serveur).
- Images et voix créées avec une IA. Polices : licence OFL (dossier `police/`).
- Si l'adresse change : corriger `og:image` dans `index.html`.
