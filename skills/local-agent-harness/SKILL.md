---
name: local-agent-harness
description: >
  Faire travailler un modèle local (Ollama, ex. Inkling 2 Mini) en autonomie sur un vrai
  projet, de façon fiable : découper la demande en tickets ou en phases courtes, lancer
  une session neuve par tâche via un adaptateur (Claude Code headless fourni), vérifier
  chaque tâche par une commande du projet, commit si vert, retour arrière sinon, relais
  entre phases par un HANDOFF.md contrôlé. Le noyau (run.sh + Markdown) est indépendant
  de l'agent. Intentions déclenchantes : "fais bosser le modèle local", "lance Inkling sur
  ces tickets", "harnais local", "fais tourner ça cette nuit en local". Ne pas utiliser
  pour un travail interactif rapide : un modèle local y est trop lent.
---

# Local agent harness

Ce qui rend un modèle local fiable ici, ce n'est pas le modèle, c'est le cadre : tâches
courtes, session neuve à chaque fois, vérification par script, jamais de reprise de
session. Données mesurées dans `references/lecons.md` (à lire avant la phase 1).

Fichiers :
- `harness/run.sh` — la boucle (modes `tickets` et `chain`). Testée : `bash tests/run_test.sh`.
- `harness/adapters/claude-ollama.sh` — Claude Code headless sur Ollama. Seul adaptateur
  testé. Un autre agent = un autre script au même contrat :
  `adapter.sh <prompt-file> <workdir> <log-file>`, réglages lus dans les variables `AGENT_*`.
  Ne pas en ajouter sans l'avoir essayé sur une tâche jetable (droits d'outils compris).
- `harness/checks/visual-diff.py` — vérification visuelle pour un travail sur maquette :
  capture Chrome, % de pixels différents, zones les pires, `compare.png` que l'agent
  peut ouvrir. Bruit de rendu mesuré : 1,4 %, ne pas viser un seuil sous 3 %. Sur une
  interface claire, utiliser `--metric content --tolerance 16`.
- `references/maquette.md` — méthode pour porter une maquette dans un produit existant
  (inventaire, ordre des tickets, jeu de données de la maquette, contrôles au pixel et
  de structure, relecture). À lire avant de découper un tel travail.
- `templates/` — `harness.conf.example`, `prompt-tickets.md`, `prompt-chain.md`.

## Phase 1 — Prérequis (vérifier, ne pas supposer)
- `ollama ps` / `ollama list` : le modèle existe ; variante à contexte élargi créée si
  besoin (voir lecons.md). Prévenir l'utilisateur : le modèle occupe la mémoire (pas de
  génération d'image en parallèle sur 32 Go).
- Le projet est un dépôt git **propre** (le harnais refuse sinon). Si ce n'est pas un
  dépôt, demander avant de faire `git init`.
- La version de l'environnement (Node, Python...) convient : la corriger avant, pas
  pendant (sinon le modèle rétrograde des dépendances).

## Phase 2 — Découper
- Choisir le mode : `tickets` si les tâches sont indépendantes, `chain` si ce sont les
  étapes d'une même fonctionnalité.
- Une tâche = un fichier `.md` court : le problème ou l'objectif, les règles métier
  **déjà tranchées** (demander à l'utilisateur ce qui ne l'est pas), et un **Done when**
  que `VERIFY_CMD` peut prouver (tests nommés avec dates fixes, build, check spécifique).
- Viser 2 à 30 min par tâche. Une tâche qui demande plus d'une dizaine de fichiers est à
  recouper.
- Écrire les contraintes connues dans la tâche (chemins de données, pas de rétrogradation,
  formulaire qui marche sans JS...) : le modèle ne devine pas ce qui n'est pas écrit.
- Ce que seule cette tâche doit produire (un rapport, une section de README) se vérifie
  par une ligne `Check: <commande>` dans la tâche, lancée dans `APP_DIR` après
  `VERIFY_CMD`. Une commande en échec fait échouer la tâche (note `check failed`) et
  sa sortie est renvoyée à la tentative suivante. Sans elle, une session coupée par la
  limite de temps mais au code vert passe pour un succès, livrable manquant compris.
  Exemple : `Check: test -s REVIEW-5.md && grep -q "Fin estimée" README.md`.
- Essayer chaque nouveau contrôle (ligne de smoke test, `Check:`) sur une solution
  correcte faite à la main avant le run : un contrôle impossible à satisfaire pousse le
  modèle à le contourner plutôt qu'à faire juste (voir lecons.md, troisième run).

### Travail d'après une maquette
Suivre `references/maquette.md` : inventaire depuis la maquette, logique avant mise en
page, jeu de données qui reproduit celui de la maquette, contrôles essayés dans les deux
sens, relecture qui n'écrit que son rapport, puis passe à l'œil sur chaque état.

### Préparer un long run (plus de 10 tâches, une nuit)
Mesuré : 23 tickets sur 23 du premier coup en 4 h quand tout ceci était prêt avant
(voir lecons.md, « Run long ») :
- Une base qui passe déjà `VERIFY_CMD` (le harnais le contrôle).
- Des données de test réelles et allégées dans le dépôt, avec un README qui les décrit.
- Un smoke test qui lance le vrai serveur construit et interroge une liste de routes
  (cas nominal et cas dégradé) ; chaque ticket qui ajoute une route y ajoute sa ligne.
- Un `AGENTS.md` à la racine du projet : règles, emplacement de chaque chose, où vont
  les tests. Le prompt fourni le fait lire à chaque session.
- Des valeurs attendues exactes dans les tickets (calculées avant, sur les données).
- Un garde-fou dans `VERIFY_CMD` : échec si les fichiers de contrôle (données de test,
  smoke test, dépendances) ont été modifiés (`git diff --quiet HEAD -- <fichiers>`).
- Des tickets de relecture insérés (après le socle, à la fin) : ils rattrapent la dérive.
- Les pièges du framework écrits dans AGENTS.md et vérifiés par script (ex. Astro : tout
  fichier de `src/pages/` devient une route, un test rangé là est servi publiquement).

## Phase 3 — Configurer et lancer
Copier `templates/harness.conf.example` à côté des tâches, renseigner `APP_DIR`,
`VERIFY_CMD` (stricte : tests + build + checks utiles), `MODE`, `HANDOFF_FILE` (hors du
dépôt), `AGENT_MODEL`, `AGENT_ALLOWED` (commandes Bash minimales, jamais `git`).
`MAX_ATTEMPTS` (défaut 1) relance une tâche échouée dans une session neuve, sur le
travail déjà fait, avec la fin de la sortie de vérification. Utile surtout pour une
maquette ; au-delà de 2 ou 3 tentatives le modèle sur-corrige (voir lecons.md).
Avant la première tâche, le harnais lance `VERIFY_CMD` sur l'état de départ et s'arrête
s'il échoue déjà (sinon l'échec serait reproché au modèle). Mettre `VERIFY_BASELINE=no`
seulement quand la vérification est rouge tant que le travail n'est pas fait (maquette).
Si la vérification affiche une ligne `score: <nombre>` (plus bas = mieux, c'est le cas de
`visual-diff.py`), chaque nouvelle tentative repart de la meilleure, et une tâche échouée
garde la meilleure dans `<tâche>.failed.diff`.
Lancer `harness/run.sh harness.conf` en arrière-plan. Après une coupure (plantage, veille,
arrêt), relancer la même commande : les tâches déjà validées (commit vérifié) sont
sautées. Si une tâche a été coupée en cours, le harnais refuse de démarrer tant que ses
modifications partielles sont là : les relire, puis les garder ou les jeter. Ne pas sonder pendant l'exécution.

## Phase 4 — Relire (le harnais ne remplace pas la relecture)
`OUT_DIR/results.tsv` dit ce qui est vert, pas si c'est juste. Pour chaque commit :
lire le diff, relancer soi-même la vérification, tester le comportement réel (serveur +
curl, navigateur pour une UI). Pour un échec : lire `<tâche>.failed.diff` et le log
avant de relancer quoi que ce soit. Rapporter : durée, statut, ce qui a été corrigé à la
main. Ajouter toute nouvelle leçon mesurée à `references/lecons.md`.
