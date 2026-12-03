# 📘 Le Manuel du Bon Développeur

Ce guide est notre référence vivante. Il rassemble les meilleures pratiques de l'ingénierie logicielle, de la conception initiale jusqu'au déploiement.

---

## 1. Cahier des Spécifications & Découpage des Tâches

Un bon code commence toujours par une compréhension claire du problème.

### Rédiger un bon cahier de specs (RFC / PRD)
Un document de spécifications efficace doit répondre au **Pourquoi**, au **Quoi**, et au **Comment** :
* **Contexte & Objectifs :** Quel problème résout-on ? Quelle est la valeur ajoutée pour l'utilisateur ?
* **User Stories & Critères d'Acceptation :** 
  * *Format :* "En tant que [rôle], je veux [action] afin de [bénéfice]."
  * *Critères (Gherkin) :* Étant donné [contexte], Quand [action], Alors [résultat attendu].
* **Cas limites (Edge Cases) & Gestion d'erreurs :** Que se passe-t-il si le réseau coupe ? Si l'utilisateur entre des données invalides ?
* **Hors périmètre (Out of Scope) :** Ce que l'on décide explicitement de *ne pas* faire dans cette version.
* **Exigences non-fonctionnelles :** Performance, sécurité, accessibilité, volumétrie attendue.

### Découper les tâches efficacement
* **Méthode INVEST :** Une tâche doit être **I**ndépendante, **N**égociable, **V**alorisante, **E**stimable, **S**uffisamment petite (Small) et **T**estable.
* **Découpage vertical vs horizontal :** Privilégier le découpage vertical (une fine tranche fonctionnelle de la base de données jusqu'à l'interface utilisateur) plutôt que par couche technique (ex: tout le backend puis tout le frontend).
* **Règle des 2 jours :** Si une tâche prend plus de 2 jours de développement, elle est probablement trop grosse et doit être redécoupée.

---

## 2. Principes de Clean Code & Bonnes Pratiques

* **Nommage explicite :** Les variables, fonctions et classes doivent révéler leur intention. Éviter les abréviations obscures.
* **Fonctions courtes et atomiques :** Une fonction = une seule responsabilité. Moins il y a de paramètres, mieux c'est (idéalement 0 à 2).
* **Les principes fondamentaux :**
  * **KISS** (*Keep It Simple, Stupid*) : La solution la plus simple est souvent la meilleure.
  * **DRY** (*Don't Repeat Yourself*) : Factoriser la logique métier répétée (mais accepter un peu de duplication si l'abstraction rend le code trop complexe).
  * **YAGNI** (*You Aren't Gonna Need It*) : Ne pas coder de fonctionnalités "au cas où".
* **Les principes SOLID :**
  * **S**ingle Responsibility : Une classe n'a qu'une seule raison de changer.
  * **O**pen/Closed : Ouvert à l'extension, fermé à la modification.
  * **L**iskov Substitution : Les classes filles doivent pouvoir remplacer leurs classes mères sans casser le programme.
  * **I**nterface Segregation : Mieux vaut plusieurs interfaces spécifiques qu'une seule interface générale.
  * **D**ependency Inversion : Dépendre des abstractions, pas des implémentations concrètes.

---

## 3. Architecture & Design Patterns

### Patterns les plus courants
* **Création :**
  * *Factory / Builder :* Déléguer et structurer la création d'objets complexes.
  * *Singleton :* Garantir une instance unique (à utiliser avec parcimonie, préférer l'injection de dépendances).
* **Structure :**
  * *Adapter :* Faire collaborer des interfaces incompatibles (ex: wrapper autour d'une API tierce).
  * *Decorator :* Ajouter dynamiquement des responsabilités à un objet sans modifier son code.
* **Comportement :**
  * *Strategy :* Encapsuler des algorithmes interchangeables (ex: différents modes de paiement).
  * *Observer :* Notifier automatiquement plusieurs objets d'un changement d'état (architecture événementielle).

### Architecture logicielle
* **Séparation des préoccupations :** Isoler le domaine métier (Business Logic) des détails techniques (Base de données, Framework web, UI). Exemples : *Architecture Hexagonale*, *Clean Architecture*.

---

## 4. Bases de Données & Modélisation

* **Modélisation Relationnelle (SQL) :**
  * Respecter les formes normales (jusqu'à la 3NF) pour éviter les anomalies de mise à jour.
  * Utiliser des clés primaires robustes (UUIDv7 ou BigInt auto-incrémenté) et des contraintes d'intégrité référentielle (`FOREIGN KEY`).
* **Performance & Indexation :**
  * Indexer les colonnes utilisées dans les clauses `WHERE`, `JOIN` et `ORDER BY`.
  * Attention au problème des requêtes **N+1** (utiliser le *Eager Loading* / jointures appropriées).
  * Utiliser `EXPLAIN ANALYZE` pour diagnostiquer les requêtes lentes.
* **Transactions (ACID) :** Garantir l'atomicité des opérations critiques (ex: virement bancaire).
* **NoSQL vs SQL :** Choisir SQL par défaut. Opter pour NoSQL (Document, Clé-Valeur, Graphe) uniquement pour des besoins spécifiques (schéma très dynamique, très haute vélocité d'écriture, cache).

---

## 5. Qualité, Tests & Git

### La Pyramide des Tests
1. **Tests Unitaires (Base large) :** Rapides, isolés, testent la logique métier pure.
2. **Tests d'Intégration (Milieu) :** Vérifient l'interaction entre modules (ex: API + Base de données).
3. **Tests End-to-End / E2E (Sommet étroit) :** Simulent le parcours réel de l'utilisateur dans l'interface.

### Workflow Git & Code Review
* **Commits atomiques et sémantiques :** Suivre la convention *Conventional Commits* (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`).
* **Pull Requests (PR) courtes :** Une PR de 200 lignes est relue attentivement ; une PR de 2000 lignes est survolée.
* **Bienveillance en Code Review :** Critiquer le code, jamais la personne. Expliquer le "pourquoi" derrière une suggestion.

---

## 6. Sécurité & Observabilité

* **Sécurité (OWASP Top 10) :**
  * Ne jamais faire confiance aux entrées utilisateur (Validation stricte côté serveur).
  * Protéger contre les injections SQL (requêtes préparées) et XSS.
  * Ne jamais stocker de secrets (clés API, mots de passe) dans le code source (utiliser des variables d'environnement ou un coffre-fort).
* **Observabilité :**
  * **Logs structurés** (JSON) avec des niveaux pertinents (`DEBUG`, `INFO`, `WARN`, `ERROR`).
  * **Métriques & Alerting :** Surveiller la latence, le taux d'erreur et l'utilisation des ressources.