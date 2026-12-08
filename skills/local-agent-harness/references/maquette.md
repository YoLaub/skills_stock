# Porter une maquette dans un produit existant avec le modèle local

Méthode éprouvée sur la refonte du tableau de bord IA Local (run 5, 2026-12-08) :
17 tickets, 16 PASS, écrans stables à 0 – 0,7 % de la maquette. Inspirée du skill
`maquette-vers-produit` (inventaire exhaustif, la maquette fait foi), adaptée à un
agent qui ne voit que ce que les contrôles lui disent. Lire avant de découper.

## 1. Inventaire, fait depuis la maquette (avant tout ticket)
Un fichier de cases à cocher, hors du dépôt de l'agent ou en lecture seule pour lui :
- la coque (en-tête, navigation, colonne, typographie) : ce que tous les écrans
  héritent ;
- chaque écran **et chacun de ses états** (vide, erreur, en cours, interrompu...), avec
  les classes, les textes exacts et les règles (tri, format des nombres) ;
- les **données nouvelles** : tout ce que l'écran affiche et que l'app ne sait pas
  encore calculer. Une case sans donnée derrière est un ticket de logique, pas une
  fonctionnalité à raboter ;
- les écarts entre la maquette et l'app (l'app trie par nom, la maquette par taille) ;
- les contradictions **dans** la maquette : elles remontent à l'utilisateur, l'agent
  ne les arbitre pas.
Une case se coche quand le ticket est vérifié **et** que l'écran a été regardé.

## 2. Ordre des tickets
1. La logique d'abord, un ticket par donnée nouvelle, en TDD, dans `src/lib` (ou
   l'équivalent). Courts (5 – 25 min) et sûrs.
2. La coque : la feuille de style de la maquette importée **telle quelle** (pas
   recopiée), l'ancienne supprimée.
3. Une page par ticket, en reprenant le HTML de la maquette et ses classes.
4. Une relecture de code, qui **n'écrit que le rapport** (voir 5).
5. Une relecture de la doc.
Reporter à un lot suivant ce qui n'est pas de la même nature (thème sombre, autre mode
d'affichage) : un lot = un inventaire.

## 3. Ce qu'il faut préparer avant le run
- **Un jeu de données qui reproduit celui de la maquette** (mêmes noms, mêmes nombres,
  mêmes dates : fixer les dates de fichiers dans un `mtimes.json`). Sans lui, aucune
  comparaison au pixel n'a de sens.
- **Un script de capture** propre au projet : il lance l'app construite sur ces
  données (faux services compris), capture un écran en 1280 × 800 avec Chrome headless,
  et appelle `harness/checks/visual-diff.py --metric content --tolerance 16`. Il doit :
  - lancer Chrome en asynchrone si un faux service vit dans le même processus ;
  - **tuer ce qu'il lance sur toute sortie** et refuser de démarrer si son port est pris
    (sinon un serveur fantôme répond aux contrôles suivants avec des données effacées) ;
  - offrir un mode `--fetch <chemin>` qui imprime le HTML d'une page, pour les
    contrôles de structure.
- **Les images de référence** rendues depuis les fichiers HTML de la maquette, avec le
  même Chrome et la même taille.
- Maquette, données, script et références dans le garde-fou de `VERIFY_CMD`
  (`git diff --quiet HEAD -- design fixtures scripts/visual.mjs ...`) et dans AGENTS.md.

## 4. Quels contrôles, sur quels écrans
- **Écrans stables** (aucune heure, aucun état vivant) : comparaison au pixel, seuil
  3 % avec la métrique `content` (part des pixels de contenu qui diffèrent ; la
  métrique `all` est inutilisable sur une interface claire, l'ancien design n'y
  dépassait pas 6 %). Calibrer sur une page portée à la main : ~1 %, alors qu'un mauvais
  tri ou une ligne non surlignée donne 6 – 17 %.
- **Écrans vivants** (durées, heure courante, processus) : contrôles de structure,
  `node scripts/visual.mjs --fetch /chemin | grep -q 'class="kv"'`. Chercher
  `class="..."` complet, jamais un nom de classe nu (les styles sont souvent inclus dans
  la page et le nom y apparaît toujours).
- Chaque motif doit être **présent dans la maquette et absent de l'app actuelle** :
  vérifier les deux sens avant le run. Un motif déjà présent ne prouve rien ; un motif
  absent de la maquette pousse l'agent à tricher.
- Mettre dans le ticket de chaque page ses lignes `Check:` (comparaison ou structure),
  plus les lignes de smoke test dont le texte change.

## 5. Le ticket de relecture
Mesuré : un ticket « relis et corrige » dérive. L'agent a renommé des classes dans
5 fichiers, cassé une page, atteint la limite deux fois, sans écrire le rapport. Donc :
- il **n'écrit que** `REVIEW-n.md` : constats, ce qu'il propose, ce qu'il laisse et
  pourquoi, une section « Classes » (classes utilisées absentes de la feuille de style) ;
- `Check: git diff --quiet HEAD -- src` et `Check: test -s REVIEW-n.md && grep -q Classes REVIEW-n.md` ;
- ses propositions deviennent des tickets séparés, ou sont faites à la main.

## 6. Après le run : regarder
Les contrôles ne voient pas tout. Sur le run 5, trois écarts ont passé tous les
contrôles (rafraîchissement absent sur une page, liste non tronquée, message d'erreur
répété). Capturer **chaque état** de l'inventaire sur le jeu de données de la maquette
et le mettre à côté de la maquette. Chaque écart trouvé : test qui échoue, correctif,
et si possible une ligne de smoke test pour qu'il ne revienne pas.
