# CLAUDE.md — CONCLUDE : ENQUÊTES

Nom du jeu : **CONCLUDE : ENQUÊTES** (nom sous l'icône : « Conclude »). Anciens noms de travail : SCREENSHOT,
TRACE — ils restent dans les identifiants internes (cible Xcode `Screenshot`, package `ScreenshotKit`,
`Trace.*` pour le design, bundle `com.aizenpyth.screenshot`, à ne pas changer : TestFlight y est lié).
Studio : Akaito Games. Logo maître : `docs/brand/logo_conclude_master.png` ; dérivés (handoff final §H) : icône
`Screenshot/Assets.xcassets/AppIcon.appiconset`, `Art.xcassets/Brand/logo_tile`. Logos du studio :
`docs/brand/akaito_*.svg` (fil rouge `Trace.Colors.studioThread`) ; au lancement, `StudioLogo` est dessiné en SwiftUI sur le
son `akaito_intro_son`, puis la tuile du jeu (3,4 s, passable d'un toucher, aucune vidéo).

Jeu iOS d'**enquête psychologique / investigation numérique** qui se joue entièrement dans
l'interface d'un téléphone. Le joueur a un accès temporaire au téléphone d'une personne liée à une
affaire et doit, avant la fin du temps imparti, lire, chercher, remonter dans le temps, croiser les
informations et désigner le bon suspect.

**Le téléphone est le jeu.** Pas de personnage qui se déplace, pas de 3D, pas de visual novel, pas de
cinématiques, pas de jump scare. Proposition de valeur : « Je fouille un téléphone pour résoudre une
affaire avant que le temps soit écoulé. »

## Principes non négociables

- **Le temps est la mécanique centrale.** Chaque action coûte du temps (lire, charger l'historique,
  chercher, analyser une photo, ouvrir une localisation, récupérer un message, tenter un code).
  Le joueur doit sans cesse se demander si une information vaut les secondes qu'elle coûte.
- **Le jeu ne conclut jamais à la place du joueur.** Aucune fiche, aucun écran ne dit « X ment ».
  Le dossier des suspects ne fait que regrouper ce que le joueur a trouvé et coché.
- **Un téléphone réel est plein de banalités.** La majorité du contenu n'est pas un indice
  (CaseLint vérifie > 70 % de « bruit »). Fausses pistes vraies, informations inutiles, contradictions.
- **Un mauvais choix s'explique.** Le résultat n'est jamais « bon / mauvais » : ce que le joueur a
  trouvé de juste, ce que ça voulait vraiment dire, ce qu'il a manqué (révélé progressivement).
  La solution complète n'est montrée que sur demande, pour garder l'envie de rejouer.
- **Identité** : mystérieuse, moderne, réaliste, légèrement sombre, premium, adulte (16–40 ans).
  Noir, blanc, gris, quelques accents, transparences, flou, lignes fines. Aucune illustration de
  personnage, aucun style enfantin ou cartoon. **Photos et portraits générés**, comme de vraies
  photos de téléphone : voir « Images ».

## Structure du dépôt

```
Screenshot.xcodeproj/     Coquille de l'app iOS (+ schéma partagé « Screenshot »)
Screenshot/               App : ScreenshotApp.swift, Assets.xcassets (icône), InfoPlist.xcstrings
ScreenshotUITests/        Tests d'interface (XCUITest) : parcours principal joué sur simulateur
Configs/Screenshot.xcconfig  Bundle ID, version, signature (source unique) ; Configs/Info.plist = écran de lancement
.github/workflows/        ios-build.yml (compilation iOS, chaque push) · tests-linux.yml (chaque push) ·
                          ios-testflight.yml (manuel + PR vers main). Contenu de référence : docs/CI_WORKFLOWS.md
docs/TESTFLIGHT_SETUP.md  Signature et TestFlight sans Mac
docs/CASE_AUTHORING.md    Écrire une nouvelle affaire (JSON)
docs/archive/             ARCHIVÉ / LEGACY — anciens prompts de cinématiques, ancien audit (hors production)
docs/CASE_PRESENTATION.md Présentation d'une affaire par son dossier (aucune cinématique)
docs/appstore/            Fiche App Store (brouillon) et politique de confidentialité (à publier)
docs/design_v4/           Handoff V4 « Dossier lisible » (NE PAS MODIFIER) — couche visuelle en vigueur
docs/design_ux_v3/        Handoff UX V3 « Digital Investigation Interface » (NE PAS MODIFIER) — flux, états, règles UX
docs/design_final/        Handoff FINAL V3.0 (NE PAS MODIFIER) — parcours, écrans 01–15 (visuel remplacé par UX V3)
docs/design/              Handoff design SCREENSHOT v1.0 (NE PAS MODIFIER) — tokens du téléphone
docs/brand/               Logo CONCLUDE : ENQUÊTES (source de l'icône)
docs/design_trace/        Handoff TRACE v2 « dossier d'enquête » (NE PAS MODIFIER) — tout ce qui est hors du téléphone
docs/design_story/        Handoff « Mode Histoire » (NE PAS MODIFIER) — Bureau à 3 modes, écrans h01–h19, décors, PNJ (3D abandonnée)
docs/game_modes/          ALIBI.md, STORY.md (mode Histoire) ; docs/story/ : architecture, personnages, scènes,
                          progression, sauvegarde du mode Histoire (comment ajouter chapitre, scène, PNJ, décor…)
DESIGN_INTEGRATION.md     État de l'intégration du handoff + conflits à trancher
docs/game_modes/          ALIBI.md (le mode), ALIBI_CASES.md (les vérifications livrées, écrire la suivante)
docs/game_design/         difficulté et chemin minimal de chaque affaire (README + case_00N.md)
ScreenshotKit/            Package Swift contenant tout le jeu
  Sources/CaseEngine/     Moteur en Swift pur (Foundation). Testable sous Linux.
    Model/                CaseFile (affaire), Moment (heure murale), ItemRef, GameRules, loader, validateur
    Engine/               Investigation (timer, coûts, données visibles, événements live, verdict),
                          MessageSearch, Verdict/score, CaseIndex, CaseAnalysis (résolvabilité)
    Support/              GameClock (SystemClock / ManualClock)
  Sources/CaseLibrary/    Données : Resources/Cases/case_XXX.json (enquêtes) + alibi_XXX.json (mode ALIBI) + Resources/Rules/rules.json
  Sources/ScreenshotUI/   Interface SwiftUI (iOS uniquement, fichiers entourés de #if os(iOS))
    Session/              GameSession (moteur, navigation, versement, bannières, haptiques), ProgressStore (tentatives,
                          meilleur résultat par niveau), Preferences (réglages, temps détendu), Player (enquêteur
                          choisi, rangs, affectation), Tutorial (3 bulles du #001), AudioDirector (sons)
    Phone/                Le téléphone : barre d'état, accueil, bannières, et chaque app (Apps/)
    Screens/              RootView (flux), AlibiScreens (mode ALIBI), LaunchScreen (01), TitleScreens (02 titre, 02b reprise, 03 qui enquête ?),
                          DossierView (04 briefing), CaseOpening (notification → téléphone), InvestigationShell (téléphone,
                          pause, versement), InvestigationView (Carnet + Indice), EndScreens (09 conclusion, 10
                          vérification, 11 rapport, 12 affectation), DeskScreens (Bureau, Archives, Enquêteur),
                          MetaScreens (niveaux, archive, Paramètres)
    Components/           Avatar/Portrait, PhotoCard (photos, documents), Pinnable (toucher → étiquette « Verser au dossier », appui
                          long = raccourci), FilingSheet (fiche « pièce versée »), CoachBubble (conseils),
                          Dossier (intercalaires, fiches suspect, tirages, fil rouge, chronologie lignée), Controls
    Story/                Mode Histoire en 2D (aucune 3D) : StoryCoordinator, scène en compte rendu d'entretien
                          (StoryScenePlayer), écrans h01–h19 sur papier, StoryRootView
    Theme/, Support/      Tokens du téléphone (Theme.swift), du dossier V4 (TraceDesign.swift + ConcludeKit.swift :
                          bureau, kraft, papier, encre, tampons, tirages, boutons ; StoryDesign.swift), L10n, dates,
                          ArtLibrary (images livrées : Art.xcassets)
    Resources/            Localizable.xcstrings (fr + en), Sounds/ (générés : scripts/audio/gen_sounds.py, sons du mode
                          Histoire : gen_story_sounds.py), Fonts/ (Newsreader, IBM Plex Sans, IBM Plex Mono,
                          Caveat — OFL)
  Sources/StoryEngine/    Mode Histoire, moteur en Swift pur (Foundation) : personnage, décors, scènes, campagne,
                          StoryDirector (déterministe), validateur, sauvegarde versionnée + migrations
  Sources/StoryLibrary/   Données de l'histoire : Resources/Story/{characters,npcs,locations,campaign}.json + scenes/
  Sources/CaseLint/       CLI : valide chaque affaire et vérifie qu'elle est résolvable dans le temps (+ l'histoire)
  Tests/                  CaseEngineTests (moteur), CaseLibraryTests (affaires, parties complètes,
                          traductions, absence de vocabulaire de l'ancien prototype), StoryEngineTests (histoire)
scripts/                  test.sh, setup-linux-swift.sh, audio/ (sons), story/ (générateurs de l'histoire)
```

## Deux modes

- **Enquêtes** (le cœur) : « Qui est responsable ? », 4 suspects, 8 min. Difficulté progressive #001 (très accessible,
  tutoriel) → #005 (intermédiaire +). Chaque affaire a son `minimalPath` (docs/game_design).
- **ALIBI** (« VÉRIFIER. CROISER. CONCLURE. ») : une personne, une déclaration, 3–6 min, verdict ALIBI CONFIRMÉ /
  ALIBI CONTREDIT. Carte secondaire sur le Bureau. `mode: "alibi"`, `claim`, `solution.alibiHolds`, numéros ≥ 101
  (affichés ALIBI #001). Voir docs/game_modes/ALIBI.md.

## Modèle de la 1.0 (décision du porteur de projet, 22 décembre 2026)

- **1.0 entièrement gratuite** : aucun achat intégré, aucune pub, aucun abonnement, aucun compte, aucune donnée collectée.
  Tout est accessible : 5 enquêtes, 3 ALIBI, chapitres 01 et 02 de l'Histoire, avec la progression normale du jeu.
  `StoreKit` ne sert qu'à la demande d'avis d'Apple. `FreeReleaseTests` refuse tout code d'achat.
- Ne jamais écrire « gratuit pour toujours », ni annoncer de contenu payant ou à venir.
- Dernière enquête encore ouverte résolue → écran de remerciement, une fois (`ThanksView`, règle `GameCompletion`) :
  avis App Store et partage. Demande d'avis d'Apple après la 2ᵉ enquête résolue, jamais après un échec.
- **1.0 gelée (22 décembre 2026)** : plus aucune nouveauté, seulement des corrections. Deux ajouts demandés par le porteur de projet le 23 décembre :
  modes ouverts dès l'entrée, rappels. Les idées vont dans `docs/IDEES_1_1.md`.
- Enquêtes #006–#008 et ALIBI #004–#005 : reportées à une mise à jour (sur une branche à part le jour venu).
- `site/` = site statique (accueil, confidentialité, assistance ; fr + en), publié depuis la branche `gh-pages`
  (`git subtree push --prefix site origin gh-pages`).

## La 1.1 (branche `release/1.1`, suivi dans docs/SUIVI_1_1.md)

**Première version publiée (décision du porteur de projet, 23 décembre 2026)** : la 1.0.0 ne sort pas, `release/1.0` est
arrêtée. La fiche App Store se met à jour depuis `release/1.1`. Pas de musique dans le jeu : voix, bruits et logo seulement.

- **La Confrontation** (`confrontations`, `ConfrontationExchange.swift`, `ConfrontationView`) : entre « Qui est
  responsable ? » et la vérification, chrono arrêté. 3 déclarations, une pièce du Carnet ou « Laisser passer » ; deux
  erreurs = avocat. Même mise en scène pour tous, aucun jugement à l'écran, aucun effet sur la note. « Revenir au
  dossier » une seule fois, s'il reste du temps. Tampon AVEUX COMPLETS / AVEUX PARTIELS / SILENCE. Pas en ALIBI.
- **L'affaire du jour** (`Model/Daily.swift`, `DailyStore`, `DailyView`) : 60 défis d'une minute (30 mensonges, 15
  chronologies, 15 codes) dans `Resources/Daily/daily.json`, **écrit par `scripts/daily/gen_daily.py`** (jamais à la main).
  Date locale, 2 essais, une explication, partage sans la réponse, jours de suite. Onglet « Défi » du Bureau, ouvert
  dès le premier lancement ; elle remplit les rappels des autres jours de la première semaine, puis silence. Un défi modifié se résout de nouveau sans la réponse (`--blind`, puis `DailyTests`).
- **Le téléphone vivant** (`LiveEvent` : `call` + `lastsSeconds` = ça sonne puis « manqué » ; `typing` = « est en train
  d'écrire… » puis rien ; `deletion`) : `Investigation.liveSignal`, `SignalBanner`, `NewItemsPill`. Jamais nécessaire, jamais
  une pièce clé, un message supprimé reste récupérable, et une liste ouverte ne bouge jamais.
- **Et après ?** (`epilogue`, `Model/Epilogue.swift`, `EpilogueSection`) : 3 ou 4 messages ou coupures de presse sur le
  rapport, une version par fin (`solved`, `solvedSilent`, `wrong`, `timeout`), et une phrase de Lacaze (8 s au plus). Un échec
  ne nomme jamais le responsable (validateur).

- **Enquêtes #006–#008** : #006 a deux téléphones (`devices`, `PhoneSwitch`, `GameSession.takePhone`) ; un contact peut être
  dans les deux, tout autre id reste unique. #007 a un proche qui ment (`relative.lie`). Solutions et chronologies :
  docs/game_design/case_006.md à case_008.md.

## La 1.3 (branche `release/1.3`)

- **« Tranquille » ou « Défi »** (`Challenge.calm`, `PaceSheet`) : demandé une fois, retenu (`Preferences.pace`), modifiable à chaque enquête et dans
  Paramètres. Tranquille = aucun chrono, les actions ne coûtent rien à l'écran (`isTimed`) ; tout le reste est identique.
- **Défier un ami** (`ShareCard.swift`) : image + lien App Store ; jamais le responsable ni la réponse.
- **Rattraper un défi** (`DailyCatchUp`, `DailyStore.missed`) : les jours ratés récents ; un rattrapage ne compte pas dans les jours de suite.
- Demande d'avis d'Apple dès la **1re** enquête résolue (au lieu de la 2e), jamais après un échec. Depuis la 1.3.1 elle attend le Bureau (`reviewOwed`) :
  la première affaire passe par « Qui enquête ? » et l'affectation (`testReviewAfterTheFirstCaseSolved`).
- **Enquête #009 « UNE HEURE DE TROP »** (fr + en) : l'arme est un calcul d'horaire de marée. Solution : docs/game_design/case_009.md.
- Traductions : `scripts/translate.py list|merge|build|check` ; textes de la version : docs/appstore/FICHE_1_3.md.

## La 1.4 (branche `release/1.4`)

- **Enquêtes #010 à #014** (fr + en), une mécanique neuve chacune : une voix faite de vrais vocaux, une chaise visée et non une personne, des
  batteries, une grille de mots croisés, un style d'écriture. Solutions : docs/game_design/case_010.md à case_014.md.
  Le faux vocal de #010 est monté par `gen_voices.py` (`align`, `pieces`) ; `pitch` = la même voix, plus vieille ou plus jeune.
- **« Mise à jour disponible »** (`UpdateNotice`, `StoreVersion.swift`, `UpdateSlip`) : la **seule** connexion ouverte par le jeu. Elle demande à Apple le numéro de
  la version en ligne, une fois par jour au plus, n'envoie rien, et se tait sans réseau. Test : `theOnlyConnectionAsksAppleForTheVersion`.
- **« Quoi de neuf »** (`WhatsNew`, `WhatsNewView`) : une fois après une mise à jour, jamais à un nouveau joueur. `News` est à réécrire à chaque version qui
  apporte quelque chose. Tests : `-UITestStoreVersion <n>`, `-UITestNews YES`.

## Architecture — règles

1. **CaseEngine et StoryEngine n'importent jamais SwiftUI/UIKit/SceneKit.** Foundation uniquement.
2. **Aucune affaire dans le code.** Une affaire = un fichier JSON. Ajouter une affaire ne touche jamais
   le moteur (voir docs/CASE_AUTHORING.md). Les ids sont uniques dans toute l'affaire.
3. **Aucun réglage en dur.** Coûts en temps, taille des pages, score : `rules.json`.
4. **Le temps réel vient d'un `GameClock` injecté.** Jamais `Date()` dans CaseEngine. Les heures d'une
   affaire sont des `Moment` (heure murale, sans fuseau).
5. **Modèle de temps** : `écoulé = temps réel d'enquête + coûts des actions`. L'horloge du téléphone
   avance avec. Pause automatique quand l'app passe en arrière-plan.
6. **La présentation ne contient pas de règle de jeu** : elle appelle `Investigation` via `GameSession`.
   Ce qui s'affiche à l'écran est signalé gratuitement au moteur (`markSeen`). Une preuve est
   **trouvée** quand elle a été vue **et épinglée** dans le Carnet (`Investigation.isFound`) : voir ne
   suffit pas, le joueur doit reconnaître l'indice.
7. **Aucune couleur / police / taille en dur dans les vues** : `Theme.*`.
8. Textes d'interface dans le String Catalog (fr par défaut + en) via `L10n.t/f`. Le contenu d'une
   affaire est écrit dans la langue du téléphone saisi.
9. Pas de dépendance tierce sans accord du porteur de projet.

## Design — « Dossier lisible » (handoff V4, sur les flux de l'UX V3)

- Sources de vérité : `docs/design_v4/HANDOFF_V4_DOSSIER.md` pour le **visuel** (tokens, composants, rendu des écrans)
  et `docs/design_ux_v3/HANDOFF_UX_V3.md` pour la **navigation, les flux, les états, l'onboarding et les règles UX**
  (lecture seule ; les maquettes HTML citées n'ont pas été livrées). État et écarts : `DESIGN_INTEGRATION.md`.
- **Le redesign ne change aucune règle de jeu** (décision du porteur de projet) : présentation et compréhension
  seulement. Conclure reste possible à tout moment (aucun minimum de pièces ; dossier vide → confirmation) ; les
  Connexions (fils) sont une aide (jamais requises, jamais notées ni jugées). Toute règle demandée par une maquette est
  vérifiée contre `rules.json`, le moteur, les affaires, CaseLint et les tests, puis signalée, jamais imposée.
- Le dossier (hors téléphone) : `Trace.*` (TraceDesign.swift, ConcludeKit.swift) — bureau en bois sombre (`desk`, halo
  de lampe, `deskDeep` pour l'accusation, `bar`), chemises `kraft`, feuilles `paper` / `paperCard`, encre `ink` /
  `ink2`, `ivory` sur le bureau, `red` (fil, punaises, tampons, mission), `green`, `pen`. Rotations ≤ 1,5°, jamais sur
  un texte long ; « Contraste augmenté » retire rotations et textures. Polices : Newsreader (titres, noms), IBM Plex
  Sans (interface, lecture), IBM Plex Mono (numéros, heures, chrono, libellés en capitales), Caveat (notes du joueur,
  de Lacaze, verbes des fils, états vides — jamais une information indispensable, toujours doublée pour VoiceOver).
  Un seul bouton principal par écran (ivoire sur le bureau, encre sur papier).
- Le téléphone : `Theme.*` (Theme.swift) — clair, police système, couleurs d'app standard, rebord kraft autour. On y
  entre par la notification d'ouverture (une fois par affaire, puis directement). La barre d'enquête (« ‹ Dossier » · chrono ·
  Carnet) reste visible en bas pendant toute l'enquête.
- Premier lancement (décision du porteur de projet, 23 décembre 2026, remplace les handoffs et la règle d'avant) : on entre
  directement au Bureau, **tous les modes visibles et ouverts** (Enquêtes, Alibi, Histoire, avec une petite ligne sous chaque
  onglet), #001 sur le bureau ; le téléphone de #001 est à 2 touchers. Rien n'est verrouillé par #001. Le choix de
  l'enquêteur (Élise Morel / Vincent Delmas) puis l'affectation viennent après le premier rapport, quelle que soit l'enquête.
- Rappels (`ReminderPlan`, `Session/Reminders.swift`) : iOS demande l'autorisation une fois, à la première entrée au Bureau.
  Notifications **locales** seulement (aucun serveur), à 18 h 30, un par jour au plus : enquête laissée ouverte (jours 1 et 4)
  ou prochaine affaire (jours 2 et 7), puis plus rien. Réécrits quand on quitte le jeu, effacés quand on l'ouvre. Jamais un
  indice, jamais le nom d'un suspect. Un toucher ouvre le dossier. Interrupteur dans Paramètres.
- Conseils au fil de #001, une fois chacun
  (réinitialisables dans Paramètres). Lancements suivants : Bureau (Enquêtes | Alibi | Histoire).
- Temps au choix : visible avant chaque enquête (premier écran et ALIBI : 2 durées, `TimeChoice` ; dossier : les niveaux,
  dépliés tant que l'affaire n'a pas été jouée). Toujours le temps normal (Détective) par défaut. « Temps détendu » (×1,5)
  reste dans Paramètres. Le temps choisi ne change pas le calcul de la note ; il est écrit sur le résultat et le partage.
- Ouverture d'une enquête : écran noir, vibration, une seule notification tirée de l'affaire (`opening`), 3 s au plus,
  passable d'un toucher ; jamais un indice clé (testé). « Animations réduites » : simple fondu.
- Vocal de Lacaze (`briefing`) : sur le dossier (et le premier écran), joué seul une fois, gratuit, texte lisible, 15 s au
  plus (10 pour #001), même voix partout. Il ne relit pas le dossier : une tension, un détail humain. Il ne sait rien et ne soupçonne personne (le validateur refuse le prénom d'un suspect). Français parlé, pas de formule.
- Le proche (`relative`) : un fil séparé du téléphone fouillé, 4 à 6 questions auxquelles on répond par une pièce du
  Carnet. Facultatif, sans effet sur la note ; le proche ne dit jamais qui est coupable. Pas de proche en ALIBI.
- Vocaux (`voice` sur un message) : coût `listenVoice`, transcription toujours disponible ; sans fichier audio, la
  transcription seule. `scripts/audio/voices.json` + `gen_voices.py` : aucune voix générée sans l'accord du porteur.
- **Aucune cinématique, aucune vidéo, jamais** (décision définitive du porteur de projet) : l'affaire est
  présentée par son dossier (docs/CASE_PRESENTATION.md : contexte, mission, personnes, `firstLead`) et une notification.
  `introScene` et le champ `video` des scènes n'existent plus ; `NoCinematicTests` refuse tout fichier vidéo, lecteur
  vidéo ou clé de données qui en demanderait.
- **Aucune 3D** (décision du porteur de projet, 29 septembre 2026) : le mode Histoire n'utilise plus SceneKit ; ses
  scènes sont des comptes rendus d'entretien sur papier (tirages à initiales, réplique tapée, choix sur fiches).
- Verser au dossier : un toucher sur n'importe quel élément du téléphone propose l'étiquette « Verser au dossier »
  (proposée partout, jamais un indice) ; l'appui long verse directement. Carnet à 4 intercalaires : Suspects · Pièces ·
  Chronologie · Fils. Le tampon ÉLÉMENT CLÉ ne vient que des fils « contredit » du joueur, jamais des données de
  l'affaire. Jamais « Épingler », « Accuser », « Recrue », « Stagiaire » (`LocalizationTests.bannedWordsAreGone`).
- Vocabulaire : Verser au dossier, L'accuse / Le disculpe, Relier, Conclure l'enquête, « Qui est responsable ? »,
  Rapport, Classer le dossier, Bureau, Archives, Enquêteur. Pièce n° = ordre de versement.
- Conclure = maintenir 1,6 s « Maintenir : {Prénom} est responsable » (VoiceOver : confirmation) ; vérification
  1,8 s tapée à la machine puis tampon ; rapport sur papier. Non résolu : « Reprendre l'enquête » (chrono plein,
  pièces gardées) ; la solution n'est montrée que sur demande.
  Note finale = 60 · bon suspect + 25 · trouvées/total + 10 · temps restant/durée + 5 · pièces
  pertinentes/pièces − coût des indices (valeurs dans `rules.json` et l'affaire).

## Conventions

- Swift 6 (concurrence stricte), iOS 17 minimum, iPhone portrait, interface sombre.
- Code et commentaires en anglais ; docs pour le porteur de projet en français.
- Tests : Swift Testing. Toute nouvelle règle du moteur a ses tests ; toute affaire est couverte par
  CaseValidator + CaseAnalysis (tests automatiques).

## Commandes

```bash
./scripts/test.sh                        # tests + CaseLint
cd ScreenshotKit && swift test           # tests seuls
cd ScreenshotKit && swift run CaseLint   # rapport sur chaque affaire
```

Sous Linux (conteneur cloud, pas de Xcode) : `./scripts/setup-linux-swift.sh` puis
`export PATH=/opt/swift/usr/libexec/swift/bin:$PATH LD_LIBRARY_PATH=/opt/swift/usr/lib/x86_64-linux-gnu`.
L'interface (ScreenshotUI) ne compile qu'avec Xcode : c'est `ios-build.yml` (macOS) qui la vérifie.

## Images (décision finale du porteur de projet, 1.0)

- Images générées autorisées, **aucune vidéo**. 8 photos au plus par enquête (et pour l'affaire du mode Histoire),
  5 par ALIBI, indices compris, plus **un seul portrait par suspect** (ALIBI : la personne de la déclaration) et un par
  enquêteur (`Players/player_elise_a`, `player_vincent_a` ; mode Histoire : photo si le nom du modèle est gardé). Les
  factures, tickets et captures (`lines`) sont dessinés par l'app et ne comptent pas.
- Indices et photos banales ont la même présentation. L'image ne contredit jamais l'heure, la saison, le lieu ni
  `details`. Vraie photo de téléphone : cadrage imparfait, lumière banale, décor français, aucun texte ni logo inventé.
  Personne n'a l'air plus coupable ; aucun suspect reconnaissable hors de son portrait.
- **Plus de 70 % de la galerie n'est pas un indice**, partout (`NoPictureTests`) : s'il en manque, ajouter une capture
  banale (`source: screenshot`, `style: screenshot`, `lines`), jamais assouplir le test.
- « Analyser » (coût dans `rules.json`) révèle lieu, appareil et `details`. Un indice visuel y est aussi décrit de façon
  neutre, jamais conclu : le jeu reste jouable avec VoiceOver.
- `scripts/images/images.json` = la liste (description, prise gardée, cadrage du visage) ; `gen_images.py` génère, tient
  les comptes (`costs.json`, alerte à 10 $, arrêt à 20 $) et installe (`--install`) dans `Art.xcassets/{Photos,Portraits,
  Avatars}` ; `pearls.py` pose les 41 perles de #004 ; `sheets.py` met tout côte à côte. La clé vient de
  `OPENAI_API_KEY`, jamais d'un fichier. `ArtAssetsTests` vérifie qu'aucune image ne manque ni n'est en trop.

## CI / livraison

- `[captures]` dans un message de commit : `ios-build.yml` fait aussi les captures App Store 6,9 pouces et le tour du jeu sur
  iPhone SE, en taille normale et en grand texte (branches `ci/captures-appstore` et `ci/captures-small`).

- `ios-build.yml` : compilation de l'app pour le simulateur (sans signature) sur macOS, puis tests
  d'interface `ScreenshotUITests` (parcours complet) sur simulateur, à chaque push touchant l'app.
  Captures de chaque étape publiées sur la branche `ci/ui-screenshots` (+ `results.txt`).
  Options de lancement Debug pour les tests : `-UITestReset YES`, `-UITestDuration <s>`,
  `-UITestReminders YES` + `-UITestReminderDelay <s>` (rappels),
  `-UITestFirstLaunch skip|show` (skip = joueur déjà affecté, tutoriel vu ; show = tout premier lancement).
  La série complète est jouée en 4 parties à la fois (`scripts/ci/ui_part.py`), captures sur `ci/ui-<branche>-1` à `-4` ;
  `[only testNom]` dans le message n'en joue que quelques-uns, captures sur `ci/ui-<branche>`.
- `tests-linux.yml` : `swift test` + `CaseLint` (image Docker `swift:6.0-noble`), à chaque push.
- `ios-testflight.yml` : macOS, manuel ou PR vers `main`. Tests, archive signée, export, envoi
  TestFlight via clé API. Build = `<run_number + BUILD_NUMBER_OFFSET>.<attempt>`. Sans secrets :
  compile pour le simulateur seulement.
- Ne jamais mettre `DEVELOPMENT_TEAM` / `PROVISIONING_PROFILE_SPECIFIER` en ligne de commande :
  passer par `APP_TEAM_ID` / `APP_PROFILE_SPECIFIER` (sinon les cibles du package cassent).

## Feuille de route

- [x] Prototype jouable : accueil, téléphone (12 apps), timer + coûts, notifications en direct,
      recherche, corbeille, app verrouillée, dossier des suspects, indices payants, accusation,
      résultat narratif + score. Affaire #001 « LE DERNIER MESSAGE ».
- [x] Intégration du handoff v1.0 : tokens, polices, composants, écrans méta, carnet, fin de partie
      (reste : voir DESIGN_INTEGRATION.md §3)
- [x] Reprise d'une enquête (sauvegarde locale), recherche globale (toutes apps)
- [x] Quitter / reprendre, niveaux Enquêteur · Détective · Expert, carte réelle (MapKit) révélée par
      les indices, photos réalistes (styles), sons
- [x] Affaires #002–#005 : « PREMIER MÉTRO », « APRÈS LA FÊTE », « 90 SECONDES », « ROUTE DE NUIT » — chacune
      avec son téléphone (fond, batterie), ses lieux et sa structure d'indices
- [x] Direction artistique TRACE v2 : Bureau, Archives, Enquêteur, dossier ouvert, pièces à conviction, fiches
      suspects, carnet de terrain, plis d'indices, vérification finale, tampons, rapports (docs/design_trace)
- [x] Handoff final V3 : premier lancement en 4 écrans, choix de l'enquêteur, tutoriel en 3 bulles, appui long
      + feuille « Verser au dossier » dans toutes les apps, barre du dossier, Carnet en 3 onglets, conclusion
      nommée, rapport, affectation au BEN, rangs, temps détendu ; cinématiques retirées (docs/design_final)
- [x] Retour testeurs : difficulté inutile retirée (chemin minimal, indices en 3 plis, Carnet orienté), mode ALIBI (3 vérifications)
- [x] Mode ALIBI (vérifications courtes)
- [x] Mode HISTOIRE (handoff docs/design_story) : Bureau à 3 modes, création de l'enquêteur, scènes 3D SceneKit,
      chapitres 01–02 jouables (03–05 annoncés), carrière commune, bureau à 4 niveaux, sauvegarde séparée versionnée
- [x] Handoff UX V3 (docs/design_ux_v3) : BEN plat sombre, téléphone clair, barre d'enquête, « + Verser au dossier »,
      Carnet 4 onglets + Connexions, Bureau à segments, dossier, conclusion / vérification / rapport, première
      impression ; cinématiques supprimées définitivement ; aucune règle de jeu modifiée
- [x] Handoff V4 « Dossier lisible » (docs/design_v4) : bureau en bois, chemises kraft, feuilles, tirages, scellé,
      Carnet à intercalaires, fil rouge, tampons ; mode Histoire sans 3D (SceneKit retiré, scènes sur papier)
- [x] Images de la 1.0 : 63 photos et 27 portraits générés (scripts/images), anciennes photos et crédits supprimés
- [ ] Mode HISTOIRE : voix, musiques (docs/story/SCENE_SYSTEM.md), chapitres 03–05
- [ ] Affaires #006–#015 (6 suspects, 8–10 min), vérifications ALIBI #004+
- [ ] Plusieurs téléphones par affaire (le modèle `devices` le permet déjà ; UI de bascule à faire)
- [ ] iCloud
- [ ] Sons, haptiques fines, finitions d'animation, accessibilité avancée
