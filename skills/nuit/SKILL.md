---
name: nuit
description: >
  Confier du travail du projet en cours au modèle local pour la nuit, via le harnais
  local-agent-harness : découper en tickets vérifiables, essayer chaque contrôle, montrer
  le plan, lancer le run détaché, puis s'arrêter. But : économiser les tokens, le modèle
  local travaille pendant que la session est fermée. Le lendemain : /bilan-nuit.
  À lancer par l'utilisateur ("/nuit", "/nuit <objectif>").
disable-model-invocation: true
argument-hint: "[objectif, sinon déduit de la conversation]"
---

# /nuit — préparer et lancer un run de nuit

Méthode complète : le skill `local-agent-harness` (son `SKILL.md`, `references/lecons.md`,
et `references/maquette.md` pour un travail d'après une maquette). Ce qui suit est
l'enchaînement pour un run de nuit ; en cas de doute, c'est le skill qui fait foi.

**Principe d'économie.** Chaque token de préparation doit rendre la nuit plus sûre :
tickets précis, contrôles essayés. Ne pas coder soi-même ce qui peut partir dans un
ticket, ne pas relire tout le dépôt : lire ce que les tickets touchent.

## 1. Objectif
- Argument fourni : c'est l'objectif. Sinon, le déduire de la conversation (ce qui
  reste à faire) et le **faire valider en une question** avant de découper.
- Écarter ce qui ne se vérifie pas par script (choix de design, décision produit) : le
  dire, et le garder pour la journée.

## 2. Prérequis (vérifier, ne pas supposer)
- Dépôt git propre, sur la bonne branche ; la vérification du projet
  (tests + build + smoke s'il existe) passe déjà.
- Le modèle existe (`ollama list`) et la mémoire le permet (le modèle en occupe ~22 Go :
  prévenir si une autre appli lourde tourne).
- `AGENTS.md` à la racine : s'il manque, le proposer (règles, emplacements, où vont les
  tests, fichiers à ne pas toucher). C'est lui que chaque session lit en premier.

## 3. Tickets
- Dossiers : `RUNS=${LOCAL_AGENT_RUNS:-$HOME/local-agent-runs}`, nom du run
  `<projet>-<AAAA-MM-JJ>`. Préparation dans `$RUNS/.prep/<run>/` (`harness.conf`,
  `prompt.md`, `tasks/`, scripts de contrôle) ; sorties du harnais dans `$RUNS/<run>/`
  (un tableau de bord qui surveille `$RUNS` le voit en direct).
- Un ticket = 2 à 30 min : objectif, règles déjà tranchées, valeurs attendues exactes,
  **Done when**, lignes `Check:`. Ordre : logique d'abord, puis vues, puis une relecture
  « rapport seul » (contrôle `git diff --quiet HEAD -- src tests`), puis la doc.
- Un contrôle qui vérifie une logique que le modèle teste lui-même va dans le dossier de
  préparation (hors de sa portée), pas dans le dépôt.
- **Essayer chaque contrôle dans les deux sens** : il échoue sur le dépôt actuel, et il
  passe sur une solution correcte (faite dans une copie jetable quand c'est rapide).
  Un contrôle impossible à passer pousse le modèle à tricher.

## 4. Configuration
Partir de `templates/harness.conf.example` et `templates/prompt-tickets.md` du skill :
`MODE="tickets"`, `TIMEOUT_MIN=45` (60 pour une page riche), `MAX_ATTEMPTS=2`,
`GUARD` + `VERIFY_CMD` qui échoue si les données de test, les scripts de contrôle ou
`package.json` ont bougé, `AGENT_ALLOWED` minimal (jamais `git`).

## 5. Montrer, puis lancer
Montrer à l'utilisateur, en peu de lignes : les tickets (titre + durée estimée), ce qui
est vérifié, le total estimé, ce qui est gardé pour la journée. Lancer après son accord :

```sh
nohup "$H"/harness/run.sh "$RUNS/.prep/<run>/harness.conf" > "$RUNS/.prep/<run>/run.stdout" 2>&1 & disown
```

`H` = dossier du skill `local-agent-harness` (installé en lien :
`~/.claude/skills/local-agent-harness` ; sinon le chercher). Détaché (`nohup … & disown`) : le run survit à la fermeture de la session. Vérifier
que le premier ticket a démarré (`$RUNS/<run>/state.json`), donner le nom du run, puis
s'arrêter : ne pas surveiller, c'est le but. Rappeler : « demain, `/bilan-nuit` ».
