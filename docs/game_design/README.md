# Difficulté et chemin de résolution des affaires

Retour des testeurs : « un peu trop difficile ». Règle appliquée : **difficulté intelligente = bonne, confusion =
mauvaise**. On a gardé le caractère enquête (le jeu ne donne jamais la réponse), et retiré la difficulté inutile :
indices clés cachés par la chance plutôt que par le raisonnement, objectifs vagues, preuves accessibles par un seul
chemin, textes que seule une image impossible pouvait montrer.

| Affaire | Difficulté ressentie avant → après (1–5) | Cible | Chemin minimal (pièces) | Temps pour voir l'essentiel* |
|---|---|---|---|---|
| #001 LE DERNIER MESSAGE | 3 → 1 | très accessible (tutoriel) | e_rdv, e_photo_meta, e_motive (3) | 101 s / 480 s |
| #002 PREMIER MÉTRO | 3 → 2 | accessible | e_fake_message, e_call, e_address, e_motive (4) | 96 s |
| #003 APRÈS LA FÊTE | 4 → 3 | intermédiaire | e_stairs_photo, e_yellow, e_not_in_bed, e_paul_awake (4) | 89 s |
| #004 90 SECONDES | 4 → 3 | intermédiaire | e_cue, e_key, e_swap_slot, e_insurance (4) | 79 s |
| #005 ROUTE DE NUIT | 4,5 → 3,5–4 | intermédiaire + | e_two_juliens, e_signature, e_4x4, e_same_car (4) | 141 s |
| #006 À L'HEURE PRÈS (1.1) | — → 3 | intermédiaire, deux téléphones | e_buvette, e_stage, e_two_calls, e_violin (4) | 85 s |
| #007 LE DEUXIÈME STYLO (1.1) | — → 3,5 | intermédiaire + | e_warning, e_lamp, e_pen, e_motive (4) | 151 s |
| #008 SOUS LE MAQUILLAGE (1.1) | — → 4 | la plus retorse | e_swap, e_tattoo_lie, e_call, e_motive (4) | 96 s |
| #009 UNE HEURE DE TROP (1.3) | — → 4 | exigeante, un calcul à refaire | e9_panneau, e9_uneheure, e9_savait, e9_phoque, e9_signe (5) | 171 s |
| #010 C'EST MOI, MAMIE (1.4) | — → 3 | exigeante, des voix à réécouter | e10_colle, e10_transfert, e10_atelier, e10_acompte, e10_colis (5) | 217 s |
| #011 LE PLAN DE TABLE (1.4) | — → 3 | exigeante, une place à table | e11_table, e11_echange, e11_verveine, e11_gouttes, e11_lettre (5) | 216 s |
| #012 MODE TEMPÊTE (1.4) | — → 4 | très exigeante, une batterie qui parle | e12_quatre, e12_quarante, e12_prise, e12_station, e12_montre (5) | 140 s |
| #013 QUATRE HORIZONTAL (1.4) | — → 4 | très exigeante, un message caché | e13_mots, e13_brouillon, e13_blancs, e13_sanglier, e13_cabane (5) | 213 s |
| #014 CHERS VOISINS (1.4) | — → 5 | la plus retorse, une affaire de style | e14_tic, e14_escalierb, e14_rapport, e14_cle, e14_code (5) | 175 s |
| #015 RETOUR AU NID (2.0) | — → 2 | accessible, une horloge qui note tout | e15_horloge, e15_tournee, e15_dix, e15_papier, e15_carreaux (5) | 147 s |
| #016 LA CLÉ N° 2 (2.0) | — → 3 | exigeante, une voiture qui se souvient | e16_siege, e16_arena, e16_ticket, e16_permis, e16_bus (5) | 145 s |
| #017 LA FEMME COUPÉE EN DEUX (2.0) | — → 3 | exigeante, un tour à démonter | e17_cheville, e17_montre, e17_trappe, e17_console, e17_camera (5) | 123 s |
| #018 EN LÉGER DIFFÉRÉ (2.0) | — → 4 | très exigeante, des secondes d'avance | e18_delai, e18_chat, e18_contrat, e18_sonnette, e18_billet (5) | 137 s |
| #019 TRENTE-HUIT MÈTRES (2.0) | — → 3 | exigeante, une carte d'eau | e19_ecluses, e19_niveau, e19_plan, e19_sabots, e19_dechirer (5) | 123 s |
| #020 LA VIRGULE (2.0) | — → 4 | très exigeante, quatre copies à comparer | e20_piege, e20_photo, e20_registre, e20_badge, e20_fils (5) | 151 s |
| #021 L'OMBRE DES FEUILLES (2.0) | — → 4 | très exigeante, une ombre qui donne l'heure | e21_heure, e21_croissant, e21_ronds, e21_labo, e21_lunettes (5) | 131 s |
| #022 RUE DES LILAS (2.0) | — → 4 | très exigeante, un faux trop facile | e22_testament, e22_rue, e22_logo, e22_indigne, e22_lettres (5) | 141 s |
| #023 NEUF HEURES, DEUX FOIS (2.0) | — → 4 | très exigeante, un son à écouter | e23_cloche, e23_village, e23_maison, e23_mer, e23_contrat (5) | 133 s |
| #024 LE DOSSIER BLEU (2.0) | — → 5 | la dernière, le téléphone de Lacaze | e24_badge, e24_registre, e24_machine, e24_numeriser, e24_carte (5) | 169 s |

\* estimation de `CaseAnalysis.minimalPathSeconds` (coûts en temps + lecture), niveau Détective (8 min). Les tests
exigent que l'essentiel soit visible en moins de la moitié du temps, et que #001 demande le moins de pièces.

Ce qui a changé partout :

- **`minimalPath`** dans chaque affaire : le plus petit ensemble de preuves pour comprendre la solution (validé par
  `CaseValidator`, estimé par `CaseAnalysis`, affiché par CaseLint).
- **Indices en 3 plis** : 1 = OÙ REGARDER (gratuit), 2 = QUOI COMPARER (5 points), 3 = CE QUI CLOCHE, orientation forte
  sans nom (10 points). Aucun indice ne nomme le coupable (test `levelsAndHintsFollowTheRules`).
- **Preuves clés accessibles par plusieurs chemins** (`anyOf`) quand un seul chemin reposait sur la chance.
- **Carnet** : en tête des pièces, l'objectif (ou la déclaration en ALIBI) et la prochaine étape en une ligne
  (« dites ce que montre chaque pièce » → « x versées · y reliées » → « le dossier est solide : concluez »).
- **Difficulté affichée** sur les dossiers : #001 ●, #002 ●●, #003–#004 ●●●, #005 ●●●● (sur 5).
- **Photos** : 8 images au plus par enquête, avec légende, date et source ; l'analyse donne le lieu,
  l'appareil et ce qu'on remarque. Un indice visuel est toujours écrit, de façon neutre.

Le détail par affaire (audit, chemin minimal : essentiels / secondaires / ambiance / fausses pistes / inutiles, liste
des changements, adaptations photo, risques) : `case_001.md` … `case_024.md`. Solutions, coupables et logique
centrale : inchangés.
