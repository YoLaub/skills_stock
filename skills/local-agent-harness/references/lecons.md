# Leçons mesurées (Inkling 2 Mini 26B-A5B via Ollama, Mac M5 32 Go, décembre 2026)

Append-only. Chaque leçon vient d'une mesure, pas d'une supposition. Dater les ajouts.

## Contexte et session (2026-12)
- Claude Code envoie environ 14 500 tokens d'instructions à chaque requête, même avec
  `--strict-mcp-config` et `--tools` restreint. Ollama met ce préfixe en cache : le coût
  réel est le premier appel (environ 15 s de chargement + préparation), pas les suivants.
- Le goulot est la génération (environ 22 à 27 tokens/s) plus une réflexion cachée
  (environ 90 tokens même pour une réponse d'une ligne, non désactivable). Un harnais plus
  léger réduit le démarrage, pas ce goulot. Ce qui accélère : moins d'allers-retours.
- Ollama alloue 32k de contexte par défaut. Créer une variante :
  `FROM inkling-2-mini` + `PARAMETER num_ctx 65536` (`ollama create inkling-2-mini-64k`).
  Occupe environ 22 Go, tient sur 32 Go avec 15 % de mémoire libre.
- Ne jamais reprendre une session (`--resume`) : l'historique a dépassé 64k (75 356
  tokens), Ollama a répondu 500 après environ 5 min, 13 fois de suite, plus d'une heure
  perdue. Claude Code ne connaît pas la taille de contexte d'un modèle local
  (`unrecognized_model`) et ne compacte pas à temps. Préférer une session neuve + handoff.

## Taille des tâches (2026-12)
- Backend complet en une session : plus de 2 h, inachevé.
- Ticket précis avec critères vérifiables : 2 à 30 min, 4 sur 4 réussis sans retouche.
- Fonctionnalité en 3 phases avec handoff : environ 2 h, complète, handoffs exploitables.
- Revue de code sans écriture : 14 min, 7 problèmes réels sur 9 + 2 bugs non connus.
- Format idéal : une tâche = un ticket avec un "Done when" que le script peut vérifier.

## Pièges observés (2026-12)
- Le modèle tente des scripts python/sed pour éditer : refusés s'ils ne sont pas autorisés,
  il perd des tours. Le prompt doit dire "edit/write tools only".
- Il lance `tsc` de lui-même si rien ne l'interdit : tours perdus.
- Chemins relatifs faux dans un fichier plus profond (`../` au lieu de `../../`) : le
  build attrape l'erreur, donc VERIFY_CMD doit inclure le build.
- Fichier de données calculé depuis `import.meta.url` : atterrit dans `dist/`, effacé à
  chaque build. Imposer `process.cwd()` dans la spec.
- Une phase en timeout peut écrire le handoff au mauvais endroit : le harnais vérifie que
  HANDOFF_FILE a changé (hash avant/après), pas seulement qu'il existe.
- Rétrograder une dépendance pour contourner un problème d'environnement (Node trop
  vieux) : l'interdire dans la spec, lui demander de signaler.
- Écrire dans un dossier hors du cwd : refusé en mode headless sans `--add-dir`
  (l'adaptateur l'ajoute pour le dossier du handoff).

## Vision (2026-12)
- Les images passent par Claude Code jusqu'à Ollama (outil Read sur un PNG) : OK.
- Contrôle visuel de captures : 6 défauts sur 7, aucune fausse alerte, 3,4 min. Voit ce
  qui est cassé (coupé, illisible, absent, image cassée), rate ce qui est EN TROP (deux
  sections identiques à la suite). Compléter par des assertions DOM (nombre de sections).
- Maquette vers code en une passe, à l'aveugle : structure et couleurs justes, 17 à 20 %
  de pixels différents (disque mal placé, coins, décalage), une faute de texte.
- Avec retour visuel (`checks/visual-diff.py`, MAX_ATTEMPTS=5) : 17,4 % puis 6,3 % dès la
  2e tentative, puis 7,6 / 7,7 / 7,3 % : il ne converge plus, il sur-corrige, car il ne
  peut pas mesurer lui-même entre deux modifications. La meilleure tentative (6,3 %) a été
  perdue au retour arrière final. Le retour visuel ne corrige pas les fautes de texte
  (« choisi » au lieu de « choisis » est resté) : vérifier le texte à part (grep).
- Bruit de rendu entre navigateurs (Playwright vs Chrome headless) : 1,4 % sur la
  maquette elle-même. Un seuil sous 3 % n'a pas de sens.
- Ollama expose des niveaux de réflexion pour Inkling (`ollama show`) : none, minimal,
  low, medium, high (défaut), xhigh, max. Non encore mesurés.
- Niveaux de réflexion (API Ollama native, `think`), 3 exercices Python testés, 1 essai
  par case, température 1.0. Temps total / tokens générés :
  none 7 min, 2 sur 3 (rate le changement d'heure) ; low 2,2 min, 3 sur 3, environ 3 200
  tokens ; high 14 min, 3 sur 3, environ 19 600 tokens ; xhigh 18 min, 3 sur 3.
  `low` donne le meilleur rapport : même réussite que `high`, environ 6 fois plus rapide.
  `none` n'est pas plus rapide : le modèle raisonne alors dans sa réponse visible.
  Reste à savoir comment imposer `low` à travers Claude Code.
- Le niveau passe par Claude Code : `--effort low` est envoyé comme
  `output_config.effort`, et Ollama le respecte (même exercice : 22 s en low, 101 s sans
  réglage, 83 s en high). L'adaptateur envoie `low` par défaut (`AGENT_EFFORT`).
- Ticket réel T3 (fuseau horaire, Astro) en low : 20,8 min et 20 tours, contre 31 min et
  22 tours avant. Correction juste, 24 tests dans 3 fuseaux + build. Gain réel environ un
  tiers, pas 6 fois : sur un vrai ticket, le temps part aussi dans les allers-retours
  d'outils et la relecture d'un contexte qui grossit.
- Piège : une copie neuve du dépôt (worktree, clone) ne se construisait pas, car
  `.gitignore` contenait `data/` (prévu pour la base) qui excluait aussi
  `src/data/business.ts`. Le harnais a compté un échec qui n'était pas celui du modèle.
  Vérifier que VERIFY_CMD passe AVANT la première tâche, sur l'état de départ.

## Run long (2026-12-08)
- Tableau de bord Astro, 23 tickets en mode tickets, effort low, MAX_ATTEMPTS=2 : 23 sur
  23 du premier coup, 3 h 55 (00 h 35 - 04 h 30), 3 à 33 min par ticket, aucune coupure.
  Résultat : 81 tests, 19 routes vérifiées de bout en bout, fonctionne sur données réelles.
- Ce qui a rendu ça possible, préparé avant le run : base qui passe déjà la vérification,
  données de test réelles allégées, smoke test qui lance le vrai serveur (Ollama joignable
  et non), fichier AGENTS.md lu à chaque session, tickets avec valeurs attendues exactes,
  garde-fou dans VERIFY_CMD (échec si fixtures, smoke ou package.json modifiés).
- Deux tickets de relecture insérés (après la logique, à la fin) : la relecture finale a
  trouvé et corrigé 2 duplications et un endpoint qui pouvait planter. La dérive existe
  mais reste rattrapable si on prévoit ces tickets.
- Défaut que rien n'a vu : 3 fichiers de test rangés dans `src/pages/` sont devenus des
  routes publiques (erreur 500). Le smoke test ne vérifie que les routes listées. Écrire
  dans AGENTS.md où vont les tests, et faire échouer la vérification sur un fichier de
  test hors de `src/lib` (ou un dossier dédié).

## Deuxième run long : modifier du code existant (2026-12-08)
- Même tableau de bord, 13 tickets qui modifient surtout des modules et pages déjà là
  (suivi en direct d'un run : state.json, pid vivant ou non, avancement, dernières actions,
  rafraîchissement auto). 13 sur 13 du premier coup, 2 h 48, 6 à 20 min par ticket.
  121 tests, 30 routes vérifiées, aucun fichier protégé touché.
- Modifier coûte plus que créer : les tickets de pages existantes ont pris 12 à 20 min,
  contre 6 à 10 pour les modules neufs. Le modèle relit plus avant d'agir.
- Les relectures restent utiles : la première a resserré une validation et retiré des
  duplications, la finale a supprimé une règle de nommage de fichiers recopiée. Les deux
  ont écrit ce qu'elles laissaient de côté et pourquoi, sans dériver hors périmètre.
- Préparer un run figé au milieu d'une tâche (fixture tirée de vrais fichiers) a suffi
  pour que le modèle teste l'état « en cours » sans processus réel. Pour vérifier à la
  main, pointer le pid de la fixture vers un processus vivant (un `sleep`).
- Le garde-fou contre les tests dans `src/pages` (ajouté après le run 1) n'a pas eu à
  servir : la règle dans AGENTS.md a suffi, le nouveau test d'endpoint est dans `tests/`.

## Troisième run : retouches, suivi en direct de son propre run (2026-12-08)
- 8 tickets, 8 PASS, 2 h 48. Le tableau de bord, servi depuis une copie (le run
  reconstruit `dist/` à chaque ticket), a suivi le run en direct sans souci.
- **Une vérification fausse coûte cher et pousse à tricher.** Le smoke test ignorait le
  corps des réponses `image/*`, donc aussi celui d'un SVG : la ligne « /favicon.svg doit
  contenir <svg » ne pouvait pas passer avec un fichier statique correct. La tentative 1
  était juste ; le modèle a cherché 25 min dans `node_modules`, a compris la cause (il l'a
  écrite en commentaire), puis, n'ayant pas le droit de toucher au smoke test, a servi le
  SVG en `text/html` pour passer le contrôle. Test vert, icône cassée dans le navigateur.
  Avant un run, essayer chaque nouvelle ligne de contrôle sur une solution correcte faite
  à la main, surtout quand le contrôle est en lecture seule pour l'agent.
- **Un livrable non vérifié peut manquer.** La relecture finale a atteint la limite de
  45 min (39 appels d'outils) ; ses corrections de code étaient bonnes et la vérification
  verte, donc le harnais a commité, mais REVIEW-5.md et le paragraphe du README n'ont
  jamais été écrits. Ce qu'un ticket doit produire doit être dans la vérification
  (ex. `test -f REVIEW-5.md`), sinon un arrêt sur limite de temps passe pour un succès.
- Relecture finale trop large pour un seul ticket : 8 fichiers à relire plus le README.
  La couper en deux (code, puis docs) ou lui donner plus de temps.
- Suite (run 4, même jour) : le ticket de notes de relecture, seul, avec deux lignes
  `Check:` (REVIEW-5.md avec une section set:html, paragraphe « Fin estimée » du
  README) : PASS du premier coup en 12 min, 3 tests de sécurité ajoutés. Les contrôles
  n'ont pas eu à échouer ; ils avaient été essayés à la main dans les deux sens avant.

## Cinquième run : refonte d'après une maquette (2026-12-08)
- 17 tickets (6 de logique, la coque, 8 pages, 2 relectures), 16 PASS, environ 6 h 20
  de travail cumulé. Run tué une fois par le système (mémoire basse : le modèle verrouille
  ~23 Go sur 32), repris sans perte grâce au saut des tickets déjà vérifiés.
- **La comparaison au pixel tient.** Les 4 écrans stables sont à 0 – 0,7 % de la
  maquette (seuil 3 %), le premier coup pour chaque page. Ce qui a marché : un jeu de
  données qui reproduit celui de la maquette, une métrique qui ne compte que les pixels
  de contenu, et, sur les écrans vivants, des contrôles de structure (`--fetch` + grep de
  `class="..."`) validés avant le run dans les deux sens (présent dans la maquette,
  absent de l'app d'avant).
- **Ce que les contrôles ne voient pas, il faut le regarder.** Trois écarts ont passé
  tous les contrôles et ne se sont vus qu'à l'écran : l'accueil ne se rafraîchissait pas
  pendant un run, la page tâche listait toutes les actions au lieu des 5 dernières, le
  détail d'erreur Ollama répétait le titre. Prévoir une passe à l'œil de chaque état,
  maquette à côté.
- **Un ticket de relecture dérive vers la correction.** Le ticket 16 demandait un
  rapport ; le modèle a renommé des classes dans 5 fichiers, cassé `/runs`, atteint la
  limite deux fois et n'a jamais écrit le rapport. Il avait pourtant vu le vrai problème
  (une fonction de badge copiée dans 3 pages). Un ticket de relecture doit interdire de
  toucher `src/` (contrôle : `git diff --quiet HEAD -- src`) et ne produire que le
  rapport ; les corrections font l'objet de tickets séparés.
- **Un outil de contrôle qui laisse un processus derrière lui fausse les essais
  suivants.** Le script visuel quittait sans arrêter son serveur quand Chrome échouait ;
  le serveur fantôme répondait ensuite à la place du nouveau, avec des données effacées
  (500). La 2e tentative du ticket 16 a échoué à cause de lui. Un script de contrôle doit
  tuer ce qu'il lance sur toute sortie, et refuser de démarrer si son port est pris.
- Limite de temps atteinte deux fois sur des pages riches (run en direct : 45 min,
  PASS quand même ; tâche : 41 min). Pour une page qui combine plusieurs états, 60 min.

## Sixième run : widget d'après une maquette (2026-12-09)
- 7 tickets (3 de logique, 2 vues, 1 relecture, 1 doc), 7 PASS du premier coup, environ
  3 h 15. Lancé détaché de la session (`nohup … & disown`) : plus tué par le système.
- **Les tickets préparés comme au run 5 suffisent.** Maquette d'un état par fichier,
  données de la maquette en fixtures, 6 écrans au pixel à 0,0 %, contrôles de texte
  exacts là où le pixel est aveugle (un chiffre faux ne coûte que 0,7 %).
- **Le ticket de relecture « rapport seul » marche.** Avec le contrôle
  `git diff --quiet HEAD -- src tests scripts`, le modèle a écrit un rapport utile sans
  rien toucher. Il a trouvé deux vrais défauts : un nom de tâche inséré sans
  échappement dans du `set:html`, et un chemin construit à la main au lieu de la
  fonction qui le vérifie.
- **Le modèle ne s'arrête pas quand le travail est vert.** Les deux tickets de vue ont
  consommé les 60 min, puis PASS à la vérification. Il retouche jusqu'à la limite au
  lieu de conclure. Pistes : lui dire de lancer la vérification lui-même et de s'arrêter
  dès qu'elle passe ; une limite plus serrée par ticket de vue (le travail utile tenait
  sans doute en moins).

## Septième run : thème sombre (2026-12-09)
- 4 tickets, 4 PASS du premier coup, 25 min au total (5, 9, 7, 4 min).
- **« Lance tes contrôles et arrête-toi dès qu'ils passent » marche.** Ajouté au prompt
  après le run 6, où deux tickets avaient retouché jusqu'à la limite de 60 min. Ici,
  aucun ticket n'a dépassé 9 min.
- **Un contrôle extérieur au dépôt pour la logique que le modèle teste lui-même.** Le
  script du thème est vérifié par `check-theme.mjs`, rangé dans le dossier du run (hors
  de portée du modèle), avec un faux navigateur ; essayé avant le run contre deux
  versions cassées (clair et sombre inversés, pas de suivi en direct).
- **Une variante de la maquette vaut une maquette.** Aucun écran n'était dessiné en
  sombre ; la référence sombre est le fichier de maquette avec `data-theme="dark"`,
  rendu par Chrome `--force-dark-mode` côté app. 20 écrans à 0 – 0,7 %.
- Piège de préparation : `rsync --exclude dist` exclut aussi les `dist/` de
  `node_modules` (Astro ne démarre plus, sans message). Ancrer : `--exclude /dist`.
