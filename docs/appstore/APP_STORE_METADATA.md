# App Store Connect — fiche de CONCLUDE : ENQUÊTES 1.0

À copier tel quel. ✓ = vérifié dans le projet. ☐ = à faire par le porteur de projet dans App Store Connect.

## Identité

| Champ | Valeur |
|---|---|
| Nom (30 max) | `CONCLUDE : ENQUÊTES` |
| Sous-titre (30 max) | `Fouillez. Croisez. Concluez.` |
| Bundle ID | `com.aizenpyth.screenshot` ✓ (ne pas changer) |
| Numéro d'app Apple | `6815301974` ✓ (sert aux liens « Donner mon avis » et « Partager ») |
| Version | 1.0.0 ✓ |
| Appareils | iPhone, portrait, iOS 17 ou plus ✓ |
| Catégorie | Jeux › Énigmes ; secondaire : Jeux › Aventure |
| Prix | Gratuit (0 €). **Aucun achat intégré, aucune pub, aucun abonnement** ✓ |
| Copyright | `2026 Akaito Games` |
| Langue principale | Français |
| Pays | France, Belgique, Suisse, Luxembourg, Monaco, Canada (les affaires sont écrites en français) |
| URL de confidentialité | `https://aizenpyth.github.io/JEU-MOBILE/confidentialite.html` |
| URL d'assistance | `https://aizenpyth.github.io/JEU-MOBILE/assistance.html` |

## Mots-clés (100 max)

```
détective,mystère,téléphone,indices,suspect,alibi,polar,énigme,investigation,messages,crime
```

## Texte promotionnel (170 max)

```
Un téléphone, quelques minutes, un responsable à désigner. 5 enquêtes, 3 alibis à vérifier et un mode Histoire. Sans pub, sans achat intégré, sans compte.
```

## Description (4000 max)

```
On vous confie le téléphone d'une personne liée à une affaire. Vous avez quelques minutes pour le fouiller, croiser les informations et désigner le responsable.

LE TÉLÉPHONE EST LE JEU
Messages, appels, photos, messages vocaux, agenda, notes, carte, e-mails, corbeille : tout est là, au milieu de la vie ordinaire de son propriétaire. À vous de voir ce qui compte.

CHAQUE GESTE COÛTE DU TEMPS
Lire, chercher, analyser une photo, ouvrir une localisation : le chrono avance. Cette information vaut-elle les secondes qu'elle coûte ?

LE JEU NE CONCLUT JAMAIS À VOTRE PLACE
Versez au dossier ce qui vous semble important, reliez les pièces aux suspects, puis concluez. Si vous vous trompez, le rapport vous dit ce que vous aviez vu juste et ce que vous avez manqué. La solution n'est montrée que si vous la demandez.

DANS LE JEU
• 5 enquêtes, de très accessible à exigeante, avec trois niveaux de temps
• 3 vérifications ALIBI : une personne, une déclaration, vraie ou fausse ?
• Un mode HISTOIRE en 2 chapitres
• Un proche de la victime qui vous écrit pendant l'enquête
• Un temps détendu pour jouer sans pression

SANS PUB, SANS ACHAT INTÉGRÉ, SANS COMPTE
Tout le contenu est accessible. Le jeu fonctionne hors connexion (seul le fond de carte vient d'Apple Plans) et ne collecte aucune donnée.

Les affaires sont écrites en français. Les personnes, les conversations et les situations sont fictives. Les images ont été créées pour le jeu avec une IA : aucune ne montre une vraie personne.
```

## Nouveautés de la version

```
Première version.
```

## Notes pour l'équipe de validation Apple (anglais)

```
CONCLUDE: ENQUÊTES is a single-player investigation game. The whole game takes place inside a FICTIONAL phone interface: the messages, contacts, photos, calls, mails and locations shown are written for the game. The app never reads the user's own messages, photos, contacts or location. The only permission it asks for, once, on the first launch, is notifications; it is optional and can be changed in the game's settings.

No account, no sign-in, no in-app purchase, no ads, no third-party SDK, no server. All modes (Investigations, Alibi, Story) are open from the first launch.

Notifications are local reminders scheduled on the device: one investigation left open, or the next case. One a day at most, two in all after the player leaves, then none. No push server, no token, no advertising.

How to test in two minutes: launch the app, answer the notification question as you like, tap "Ouvrir le dossier", then "Examiner le téléphone", tap once to skip the opening. You are in the phone of case #001. Open Messages, tap a message, tap "Verser au dossier". Then tap "Carnet", "Conclure l'enquête", choose a suspect and hold the button.

Fictional images were generated with an AI tool for the game; no real person is depicted. The cases are in French; the interface also exists in English.
```

## Confidentialité (« App Privacy »)

- **Données collectées : aucune** (« Data Not Collected ») ✓ — ni compte, ni pub, ni achat, ni outil de mesure, ni SDK tiers.
- Suivi : non ✓. Manifeste `Screenshot/PrivacyInfo.xcprivacy` : `UserDefaults`, raison CA92.1 ✓.
- Autorisation demandée : les notifications seulement, au premier lancement, facultative ✓ (rappels locaux, sans serveur). Chiffrement : `ITSAppUsesNonExemptEncryption = NO` ✓.

## Âge (questionnaire Apple)

| Question | Réponse |
|---|---|
| Violence réaliste | Rare / légère (une chute, un accident, des disparitions ; rien n'est montré) |
| Thèmes matures ou suggestifs | Rares / légers |
| Alcool, tabac, drogues | Rare / léger (des verres sur une table, « ivre ») |
| Horreur ou peur | Rare / légère |
| Langage grossier | Rare / léger |
| Sexe ou nudité, armes, jeux d'argent, concours | Aucun |
| Web sans restriction, contenus d'autres joueurs, messagerie, publicité | Non |

Apple calcule la tranche d'âge à partir de ces réponses.

## Captures d'écran (iPhone 6,9 pouces, 1320 × 2868)

Faites par la CI (message de commit contenant `[captures]`) sur la branche `ci/captures-appstore`. Aucune ne montre une solution.

## Droits

- Images : créées pour le jeu avec une IA ; aucune photo de tiers.
- Tous les vocaux (Lacaze dans #001 à #005, messages vocaux des affaires) : voix de synthèse, usage commercial autorisé.

## Build

1.0.0 (39.2), envoyé sur TestFlight et associé à la fiche le 22 décembre 2026. La validation App Store n'est pas demandée.
- Polices Newsreader, IBM Plex Sans, IBM Plex Mono, Caveat : licence OFL ✓.
