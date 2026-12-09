---
name: bilan-nuit
description: >
  Relire le run de nuit du modèle local lancé avec /nuit : état du run, vérification
  relancée soi-même, lecture de chaque commit et du rapport de relecture, passe à l'œil
  si c'est une interface, puis un bilan court et la suite à donner. À lancer par
  l'utilisateur ("/bilan-nuit", "/bilan-nuit <run>").
disable-model-invocation: true
argument-hint: "[nom du run, sinon le plus récent du projet]"
---

# /bilan-nuit — relire le run de la nuit

Le harnais dit ce qui est vert, pas si c'est juste. Phase 4 du skill
`local-agent-harness` (son `SKILL.md`), appliquée au run de la nuit.

## 1. Trouver le run
`RUNS=${LOCAL_AGENT_RUNS:-$HOME/local-agent-runs}`. Argument fourni : `$RUNS/<run>`.
Sinon le plus récent `$RUNS/<projet>-*` du projet en cours. Lire `state.json` :
- `running` et processus vivant : le dire (ticket en cours, avancement) et s'arrêter là ;
- `interrupted` (processus mort, machine en veille, mémoire) : le dire ; relancer la
  même commande reprend où il en était, mais **demander avant de relancer** ;
- `done` : continuer.

## 2. Vérifier soi-même
- `results.tsv` : statut, minutes, tentatives, notes (`timeout`, `check failed`).
- Relancer la vérification complète du projet et chaque ligne `Check:` des tickets.
- Lire le diff de chaque commit du run (`git log`, `git show`), et le rapport de
  relecture s'il y en a un : retenir ses vrais défauts, pas ses goûts.
- Pour un échec : lire `<tâche>.failed.diff` et la fin du log avant toute idée de
  correctif.
- Interface : la regarder pour de vrai, dans chaque état touché (navigateur, ou capture).

## 3. Bilan à l'utilisateur
Court, en commençant par la conclusion : X/Y validés, durée, ce qui est bon, ce qui
est à reprendre et pourquoi, ce qui a été vu à l'œil. Proposer la suite : correctifs
(petits : en journée ; nombreux : un nouveau `/nuit`), tickets à recouper.
Ne rien corriger ni pousser sans accord. Ajouter toute leçon mesurée au
`references/lecons.md` du skill `local-agent-harness`.
