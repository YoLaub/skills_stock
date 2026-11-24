# Revenez-y : donner une raison de revenir

Une vitrine statique se visite une fois puis s'oublie. Cette référence liste les
leviers de retour à choisir en phase 2, avec ce qu'ils coûtent. Choisir 2 ou 3, pas
tout. Chaque levier doit rester vrai : aucun contenu inventé, jamais.

Légende : observé = vu sur un site réel (meleciano.fr, 2026-11), proposé = idée
non encore éprouvée dans nos projets.

## Leviers peu coûteux (statique, sans backend)
- **Statut ouvert/fermé en direct** (observé : « Fermé aujourd'hui » dans le hero).
  Calculé côté navigateur à partir des horaires de la Content Collection, testé en
  logique pure avec des dates injectées (fuseau Europe/Paris, jours coupés midi/soir).
- **Carte datée et saisonnière** (observé : « Menu automne-hiver »). Un fichier de
  carte par saison, la date visible, une raison de revenir voir la suivante.
- **Actus fraîches** (observé : flux d'actus daté avec badge « Nouveau », un plat du
  moment, une vidéo de la pâte en coulisses). Alimenté par un fichier de contenu
  que le commerçant sait modifier, ou par un build planifié. Ne jamais afficher
  d'actus vieilles de plusieurs mois sans le dire : un flux mort fait pire qu'aucun flux.
- **Preuve sociale réelle** (observé : « 4,9 sur 5, 158 avis Google » dans la barre
  de navigation, lien vers la fiche). Reprendre le vrai chiffre et sa source, jamais
  un avis recopié ou inventé.
- **Sélection mémorisée** : le mini panier (cf. `mini-panier.md`) garde la commande
  préparée sur l'appareil.
- **Filtres de carte** (observé : « Base tomate », « Base crème », « Sans viande »).
  Aident à choisir vite, donc à repasser commande vite.
- **Ton de la copy** : une phrase de fin qui a du caractère plutôt qu'un slogan
  (observé : « Il n'y a plus rien à lire, mais tout reste à goûter… »). Voix
  humaine, un fait précis, cf. `style-guide.md`.

## Leviers à valider avec le commerçant (proposé)
- Plat du moment ou « dernière fournée » mis à jour par le commerçant.
- Rappel des jours de fermeture et des congés annoncés à l'avance.
- Carte de fidélité papier évoquée sur le site (le site la met en avant, le
  commerce la gère).
- Lien d'ajout à l'écran d'accueil du téléphone (PWA minimale : manifeste et
  icône, sans mode hors ligne complexe).

## À éviter
- Newsletter ou popup sans engagement réel du commerçant à écrire.
- Compte client, points, parrainage : c'est un produit, pas une vitrine.
- Compte à rebours ou fausse rareté.

## Question fermée type pour la phase 2
« Quels leviers de retour voulez-vous ? » (choix multiple) : statut ouvert/fermé,
carte saisonnière datée, actus, mini panier, avis Google. Ajouter une recommandation
fondée sur ce que le commerçant sait réellement tenir à jour.
