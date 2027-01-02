# Signer les autres jeux

Cette branche ne contient pas CONCLUDE et n'y touche pas. Elle sert à signer un autre jeu avec les clés Apple déjà
enregistrées dans ce dépôt, puis à l'envoyer sur TestFlight, sans recopier de secret.

- `.github/workflows/hideout.yml` : HIDEOUT. Le bloc `env` du haut dit quel dépôt, quelle version et quel identifiant.
- `scripts/ci/signature.py` : identifiant et profil chez Apple (les crée s'ils manquent, ne supprime rien).

Pour un nouveau jeu : copier `hideout.yml` et changer le bloc `env`. Seule la fiche de l'app reste à créer à la main
dans App Store Connect.
