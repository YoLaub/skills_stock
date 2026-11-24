# Mini panier (restauration rapide uniquement)

À proposer en phase 2 (question fermée) quand le commerce est un fast-food, une
pizzeria, un kebab, un snack : tout lieu où le client prépare une commande
téléphonique ou à emporter. Ne pas proposer pour un coiffeur, un artisan sans carte,
ni un restaurant à réservation.

Référence observée : meleciano.fr (2026-11, relevé en manipulant le site, pas
seulement en lisant le HTML).

## Ce que c'est, et ce que ce n'est pas
Un aide-mémoire pour préparer l'appel, pas une boutique en ligne. Rien n'est envoyé
au serveur, la commande se passe par téléphone. Avantage : zéro backend, zéro
paiement, zéro RGPD, site toujours statique. À garder tel quel. Si le client veut
du vrai e-commerce, c'est un autre projet, pas ce skill.

## Comportement observé chez Méléciano
- Chaque plat a un bouton « + Ajouter ». Une fois ajouté, il devient un sélecteur
  de quantité (moins, nombre, plus).
- Sous le plat, un volet « Un supplément ? » avec des pastilles à cocher, chacune
  avec son prix. Les suppléments sont donc rattachés à la ligne de commande.
- Une barre fixe en bas de l'écran mobile : « Ma sélection, 1 pizza, 9 € » + bouton
  « Voir ma sélection ». Elle apparaît dès le premier ajout.
- Le détail affiche « Total estimé », un gros bouton « Appeler le 06... » (lien
  `tel:`) et « Vider ma sélection ».
- Un texte honnête dit que rien n'est envoyé en ligne.
- Les plats portent parfois un conseil (« On vous conseille le supplément burrata »)
  qui joue le rôle de vente additionnelle sans pression.

## Spécification pour notre skill
1. Logique pure dans `src/lib/cart.ts` (testée en premier, TDD) : ajouter, retirer,
   changer la quantité, rattacher des suppléments, calculer le total en centimes
   (entiers, jamais de flottants), sérialiser en texte lisible pour l'appel.
2. Les prix viennent de la Content Collection `menu` existante, le panier ne
   duplique aucune donnée. Les suppléments sont une collection à part, liée à la
   catégorie ou au plat.
3. Persistance dans `localStorage` avec try/catch (mode privé, stockage refusé) :
   le panier doit fonctionner sans, simplement sans mémoire. Versionner la clé
   (`panier:v1`) et ignorer proprement un contenu périmé ou invalide.
4. Un seul îlot JS (Astro island ou script vanilla) pour le panier. Le reste du
   site reste du HTML statique.
5. Le CTA final est un lien `tel:`. Hors horaires d'ouverture, le bouton dit
   quand rappeler au lieu de proposer d'appeler dans le vide.
6. Accessibilité : boutons réels, zone annoncée (`aria-live="polite"`) pour le
   total, cibles tactiles de 44 px minimum, fonctionne au clavier, barre fixe qui
   ne masque pas le contenu en bas de page.
7. Un prix « estimé » : si la carte a des prix par taille, le panier le dit.

## Tests à écrire avant le code
- Total correct avec quantités et suppléments, en centimes.
- Retirer la dernière unité supprime la ligne.
- Contenu `localStorage` corrompu ou absent : panier vide, aucune erreur.
- Texte de récapitulatif lisible sans tiret cadratin ni emoji (cf. `style-guide.md`).
- E2E : build, puis vérifier dans le navigateur que la barre apparaît au premier
  ajout et que le lien `tel:` porte le bon numéro.

## Retour au site
Le panier persistant est aussi un levier de retour : le visiteur qui revient
retrouve sa sélection. Voir `revenez-y.md`.
