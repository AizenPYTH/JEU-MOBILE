# Signer les autres jeux

Cette branche ne contient pas CONCLUDE et n'y touche pas. Elle signe un autre jeu avec les clés Apple déjà
enregistrées dans ce dépôt, puis l'envoie sur TestFlight. Aucun secret à recopier.

## Envoyer HIDEOUT sur TestFlight

```bash
gh workflow run hideout.yml -R AizenPYTH/JEU-MOBILE --ref outils/hideout -f version=<branche ou commit> -f serveur=<https://… ou rien>
```

- `version` : ce qui est poussé sur AizenPYTH/HideOUT (branche ou commit complet).
- `serveur` : adresse du serveur de jeu. Sans elle, l'app ne joue que contre des bots.
- `-f etape=signer` : compile et signe, sans envoyer. `-f etape=apple` : identifiant, profil et testeurs seulement, sans Mac.
- Le numéro de build est calculé tout seul. Le numéro de version (1.0.0) vient du projet Xcode du jeu.
- Suivre : `gh run list -R AizenPYTH/JEU-MOBILE -b outils/hideout -L 1`.

## À respecter

- Ne travailler que sur cette branche dans ce dépôt : tout le reste est CONCLUDE, un jeu publié.
- Ne jamais afficher un secret, ni en donner un à une étape qui lance le code du jeu : le dépôt et ses journaux sont publics.
- `signature.py` crée ce qui manque chez Apple et ne supprime rien.

## Un nouveau jeu

Copier `hideout.yml`, changer le bloc `env` et le projet Xcode, puis le faire partir une première fois par un push pour que
GitHub le connaisse. L'identifiant et le profil se créent seuls. La fiche de l'app se crée à la main dans App Store Connect.
