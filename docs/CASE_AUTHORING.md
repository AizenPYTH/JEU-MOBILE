# Écrire une affaire SCREENSHOT

Une affaire est **un seul fichier JSON** dans `ScreenshotKit/Sources/CaseLibrary/Resources/Cases/`
(par ex. `case_002.json`). Le moteur ne change pas : il lit le fichier, et le jeu la propose.

Après chaque modification :

```bash
cd ScreenshotKit && swift run CaseLint && swift test
```

CaseLint signale tout id inconnu, doublon ou incohérence, et vérifie que l'affaire est résolvable
dans son temps. Les tests échouent si une affaire est invalide.

Le JSON est la seule source : il se modifie directement (les anciens scripts générateurs, qui n'étaient plus à
jour, ont été retirés).

Pour vérifier une affaire en cours d'écriture sans l'ajouter au jeu :

```bash
cd ScreenshotKit && swift run CaseLint --rules Sources/CaseLibrary/Resources/Rules/rules.json /chemin/case_006.json
```

Les affaires existantes montrent cinq structures différentes, à ne pas recopier telles quelles :
#001 (messages effacés + photo mal datée), #002 (chronologie du téléphone lui-même : où était-il quand ce
message est parti ?), #003 (versions contradictoires, horodatage des photos), #004 (objet disparu : la
copie avant le « vol », un noir qui n'était pas une panne), #005 (usurpation d'un numéro, cinq suspects).

## Structure

```jsonc
{
  "schemaVersion": 1,
  "id": "case_002", "number": 2,
  "title": "…", "tagline": "Une ligne sous le titre.",
  "synopsis": ["Paragraphe 1 du briefing", "…"],
  "objective": "Ce que le joueur doit déterminer.",
  "difficulty": 1,                 // 1 = affaires 1–5, 2 = 6–15, 3 = 16+
  "durationSeconds": 300,          // durée du niveau Détective
  "challengeDurations": { "investigator": 900, "detective": 480, "expert": 300 },  // facultatif
  "introScene": { "shots": [ … ] },                                               // facultatif
  "phoneStartTime": "2026-10-04 09:30",   // heure affichée par le téléphone au début
  "devices": [ { … } ],            // un ou plusieurs téléphones saisis
  "suspects": [ … ], "evidence": [ … ], "hints": [ … ], "solution": { … }
}
```

Toutes les heures s'écrivent `"AAAA-MM-JJ HH:MM"` (heure locale de l'affaire, sans fuseau).
**Tous les ids sont uniques dans le fichier** (messages, photos, appels…), car les preuves et les
indices y font référence.

## Un téléphone (`devices[]`)

| Champ | Contenu |
|---|---|
| `contacts` | Dont le propriétaire : `"id": "me"`, `"isOwner": true`. `avatarHue` (0–1) teinte l'avatar à initiales. |
| `conversations` | `participants` (sans le propriétaire), `messages`, `title` pour un groupe, `draft` (brouillon non envoyé). Un message : `from` (`"me"` = propriétaire), `at`, `text` et/ou `photo`. `deletedAt` = supprimé avant l'enquête → il n'apparaît que dans la Corbeille, jusqu'à récupération. `unread` = non lu. |
| `calls` | `contact`, `direction` (`incoming` / `outgoing` / `missed`), `at`, `durationSeconds`. |
| `places`, `tracks` | Lieux et historiques de position (le propriétaire `"me"` ou un ami qui partage sa position). `sharingStoppedAt` = a coupé le partage. Un lieu a `latitude` + `longitude` (vraie carte, MapKit) et `x`, `y` (0–1, carte stylisée de secours). `revealedBy` (refs `"type:id"`) : le lieu reste absent de la carte tant que le joueur n'a vu aucun de ces éléments (ou ouvert un historique qui y passe) ; sans `revealedBy`, il est connu dès le départ. |
| `photos` | `takenAt` (date des métadonnées), `source` (`camera` / `received` / `screenshot`), `from` + `receivedAt` pour une photo reçue, `place`, `device`, `scene` (le sujet : choisit l'icône), `caption` (ce qu'on voit au premier coup d'œil), `details` (ce qu'une analyse révèle). `style` (facultatif) : `standard`, `selfie`, `night`, `document`, `screenshot`, `blurry`, `old`, `quick`. `lines` : le texte lisible sur un document ou une capture, affiché en entier. |
| `calendar`, `notes`, `mails`, `browser` | Rendez-vous, notes, e-mails (`inbox` / `sent`, `attachments` = noms des pièces jointes, jamais téléchargées), historique web (`search` / `visit`, `summary` = contenu de la page). |
| `lockedApps` | App protégée par un code (`app`, `code`, `hint`) ; le code doit être déductible ailleurs dans le téléphone. |
| `wallpaper`, `batteryPercent` | L'apparence du téléphone : fond d'écran (`night`, `ice`, `shore`, `gold`, `storm`, `dusk`) et batterie au moment où il est remis (elle baisse pendant l'enquête). Chaque affaire a les siens. |
| `liveEvents` | Ce qui arrive **pendant** l'enquête, après `afterSeconds` : `message` (dans `conversation`), `call`, `reminder`, `deletion` (quelqu'un supprime un de ses messages → « Ce message a été supprimé », récupérable dans la Corbeille), `typing` (`from` écrit pendant `lastsSeconds` puis renonce). Un `call` avec `lastsSeconds` sonne avant d'être manqué. `title`/`body` = la notification, `opens` = ce qu'elle ouvre. |

### Photos, documents et portraits

Une photo sans `lines` a une image générée ; une photo avec `lines` (facture, ticket, capture) est dessinée par l'app.

- 8 photos avec image au plus par enquête, 5 par ALIBI, indices compris ; un portrait par suspect. Les textes ne
  comptent pas dans cette limite. Au moins 12 éléments dans la galerie d'une enquête, 36 au plus.
- **Plus de 70 % de la galerie n'est pas un indice** (testé, ne pas assouplir) : 5 indices demandent au moins 17
  éléments. Ajouter des captures banales plutôt que des images.
- Écrire d'abord la légende et `details`, puis l'image dans `scripts/images/images.json`, et vérifier l'image contre la
  date, l'heure, la saison, le lieu et `details`. `"ref": "<id>"` : garde le même objet d'une photo à l'autre.
- Un indice visuel est aussi écrit dans `details`, de façon neutre : ce qu'on voit, jamais ce que ça prouve
  (« le ciel est encore clair », pas « la photo n'a pas été prise le soir »).
- La légende ne contient rien qu'il faudrait analyser pour savoir.
- Les clés de `scene` acceptées sont dans `Photo.scenes` (`CaseModel.swift`) ; toute autre est refusée.

```bash
OPENAI_API_KEY=… python3 scripts/images/gen_images.py --case case_006 --dry-run   # coût estimé
OPENAI_API_KEY=… python3 scripts/images/gen_images.py --case case_006             # génère ce qui manque
python3 scripts/images/gen_images.py --case case_006 --sheet                      # planche de contrôle
python3 scripts/images/gen_images.py --case case_006 --install                    # met les prises gardées dans l'app
```

### Ouverture, proche et vocaux

- `opening` : `{ "message": "<id>" }` (un message de l'affaire) ou une accroche écrite. Jamais une pièce clé (testé).
- `relative` : `name`, `relation`, `contact`, `afterSeconds`, `intro`, `questions` (4 à 6 : `id`, `text`, `accepts` = refs
  acceptées, réactions). Sans effet sur la note ; aucune réaction ne nomme le coupable.
- 1 à 4 vocaux par enquête (4 seulement pour #010, dont le faux est fait avec les trois autres).
- `voice` sur un message : `seconds`, `audio` (fichier de `Resources/Voices`, facultatif), `tone`. `text` = la
  transcription, sans balise de jeu.

### Confrontation (`confrontations`, 1.1)

Une par suspect, toutes bâties pareil : `suspect`, `opening`, 3 `statements`, `lawyer`, `closing`, `afterwards`
(`full` / `partial` / `silent`, lus sur le rapport après le verdict). Chaque réplique = `gesture` (ce que la personne
fait, jamais interprété) + `text` (ce qu'elle dit, 260 caractères au plus).
Chaque déclaration : `statement`, `pieces` (toutes les pièces du téléphone qui la touchent, soyez généreux), `reaction`
(bonne pièce), `otherwise` (mauvaise pièce : elle reprend confiance), `unchallenged` (on laisse passer).
Un innocent dit vrai sur l'affaire et cache un petit secret à lui ; le responsable hésite, mais n'avoue l'acte que dans
`afterwards`. Le validateur refuse un suspect oublié, des longueurs trop inégales, « ment » ou « coupable » dans un geste,
et le nom du responsable sur le rapport d'un innocent.

## Niveaux de défi

Chaque affaire se joue en **Enquêteur** (15 min), **Détective** (8 min) et **Expert** (5 min) : même
scénario, mêmes preuves, seul le temps change. Sans `challengeDurations`, les durées découlent de
`durationSeconds` × les facteurs de `rules.json` (`challenges`). Expert se débloque après une réussite
en Détective. CaseLint vérifie que l'affaire reste résoluble au niveau le plus court.

## Présentation de l'affaire (dossier) — aucune cinématique

Le jeu ne contient **aucune cinématique ni vidéo** (décision définitive du porteur de projet). L'affaire est
présentée par son dossier (voir `docs/CASE_PRESENTATION.md`), écrit avec des champs déjà présents :

| Section du dossier | Champ |
|---|---|
| DOSSIER #00N · catégorie, ville, titre | `number`, `dossier.category`, `dossier.city`, `title` |
| STATUT · DIFFICULTÉ | l'état de la partie ; `dossier.rating` (1–5, sinon `difficulty` + 1) |
| LE CONTEXTE | `synopsis` (1ᵉʳ paragraphe visible, les autres dépliables) — 2 à 4 phrases courtes |
| VOTRE MISSION | `objective` |
| PERSONNES CONCERNÉES | `dossier.subjectContact` + `suspects` (nom du contact, `role`) |
| PREMIÈRE PISTE | `firstLead` : **une** phrase qui dit où commencer, jamais qui (le validateur refuse le nom du responsable) |

Puis une ouverture commune de moins de 2 s (sachet de scellé → téléphone ; déverrouillage automatique au #001,
écran verrouillé — fond `wallpaper`, heure `phoneStartTime` — pour les autres), qu'un toucher passe.
L'ancien champ `introScene` n'existe plus : les tests refusent une affaire qui le contient encore.

## Suspects, preuves, indices, solution

- `suspects` : `contact`, `role`, `statement` (déclaration à la police, montrée au briefing),
  `verdict` (texte affiché si le joueur accuse cette personne : pourquoi c'était elle / pourquoi non).
- `evidence` : une information que le joueur doit **voir puis épingler** dans le Carnet (appui long).
  Une preuve n'est « trouvée » que si tout ce qu'elle exige a été vu **et** qu'au moins un de ses
  éléments est épinglé (épingler la photo vaut pour son analyse et inversement).
  - `refs` : références `"type:id"` — `message:`, `draft:`, `call:`, `photo:` (ouverte),
    `photoInfo:` (analysée), `track:`, `calendar:`, `note:`, `mail:`, `browser:`, `contact:`.
  - `anyOf: true` = une seule référence suffit.
  - `importance` : `key` (nécessaire), `supporting` (aide, disculpe), `falseLead` (vraie information
    qui mène sur une fausse piste).
  - `meaning` : ce que ça voulait vraiment dire (révélé à la fin).
- `suspects` (compléments) : `age`, `address`, `alibi` (pourquoi un innocent ne peut pas l'être —
  obligatoire pour un innocent), `alibiEvidence` (id de la preuve qui le montre), `trap` (pourquoi il
  avait l'air coupable).
- `hints` : `text` (oriente sans donner la réponse), `scoreCost` (points retirés, 0 = gratuit),
  `unlockAtRemainingSeconds` (optionnel : disponible seulement quand le chrono est descendu jusque-là).
  Les indices coûtent des points, jamais du temps.
- `solution` : `culprit`, `headline`, `summary` (une phrase), `reveal` (reconstitution pas à pas :
  `at`, `text`, `evidence` = id de la preuve affichée ● trouvée / ○ manquée), `story` (paragraphes).
- `liveEvents[].level` : `normal`, `important` ou `urgent` (bannière inversée qui reste affichée).

## Règles de conception

1. **Du bruit** : au moins 70 % des messages ne sont pas des preuves (vérifié). Conversations banales,
   photos inutiles, recherches normales, rendez-vous ordinaires.
2. **Au moins deux preuves clés** contre le coupable, dans **au moins deux applications différentes**,
   qui ne prennent leur sens qu'une fois croisées.
3. **Au moins une fausse piste** crédible par suspect innocent, et un moyen de la lever.
4. **Jamais d'indice qui conclut** : le jeu ne doit jamais écrire « X ment ».
5. Les événements en direct relancent la pression (dernière minute, contradiction tardive).
6. Difficulté : 1–5 → 4 suspects, peu de données, 5 min (exception : l'affaire #001 dure 8 min, choix du
   brief) ; 6–15 → 6 suspects, plus de contradictions,
   8–10 min ; 16+ → plusieurs téléphones, faux alibis, informations supprimées.
