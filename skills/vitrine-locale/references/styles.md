# Directions de style (pas de templates)

Un template impose une structure et enferme. Une direction de style impose seulement
une manière de voir et de sentir, la structure reste celle du cadrage. À utiliser en
phase 3 : choisir UNE direction, la nommer dans CLAUDE.md, puis la traduire en
décisions concrètes (palette, typo, bordures, mouvement, ton).

Une direction est une famille de décisions cohérentes. Ne pas en mélanger deux sur la
même page. Les fiches détaillées (traits, pièges, références de sites) sont dans
`styles-references.md`, à lire pour les 2 ou 3 directions retenues, pas en entier.

## Méthode de choix
1. Partir du métier (tableau plus bas), pas de la mode du moment.
2. Poser les 5 questions de sélection (source : Uxomnia) : qui est le public, quels
   sont les codes du secteur, quel est l'objectif de la page (appeler, réserver,
   venir), quelle est la maturité de la marque (logo, couleurs, photos existants),
   quel volume de contenu.
3. Proposer 2 ou 3 directions par question fermée, chacune décrite par un écran en
   une phrase et par son risque principal. Recommander l'une des trois.
4. Le choix verrouille : typographie, couleurs, forme des boutons, bordures, rythme,
   style des images, ton de la copy. Un composant qui ne ressemble pas à la direction
   est celui qui change.
5. Contraste AA vérifié par calcul, jamais à l'œil (cf. `ux-seo-conventions.md`).
6. Partir des vrais éléments du commerce (enseigne, photos, carte papier, couleurs
   existantes). Ne jamais reprendre telles quelles les palettes ou typos d'un outil de
   recommandation : leur sortie est la même pour tous les restaurants, donc générique.

## Quoi proposer selon le métier
Jugement de ce skill, croisé avec les fiches « Best For / Do Not Use For » de
ui-ux-pro-max et les articles Uxomnia. Ces sources visent surtout des applications,
d'où la nécessité de ce tri. À remettre en cause projet par projet.

Restauration rapide (fast-food, pizzeria, kebab, snack, food truck). Appliquer d'abord
les attendus du secteur : horaires visibles, vraies photos de plats, couleurs chaudes,
carte lisible. Anti-patterns relevés par ui-ux-pro-max : photos médiocres, horaires
périmés ou cachés.
- Anti-Polish / hand-drawn (observé : meleciano.fr, pizzeria), Neubrutalism, Vintage
  Analog, Vibrant & Block-based (contraste à calculer), Nature Distilled pour le
  healthy ou le sain, Dark Mode pour un snack du soir.
- À éviter : Bauhaus à dominante bleue (froid sur de la nourriture), glassmorphism sur
  photos chargées, Neumorphism.

Restaurant traditionnel, boulangerie, café : Editorial Grid, Nature Distilled, Vintage
Analog, Minimalism & Swiss (si de vraies photos et peu de texte).

Coiffeur, barbier, tatoueur : Dark Mode, Exaggerated Minimalism, Editorial Grid.
Pour un univers tatouage ou alternatif : Retro-Futurism / Y2K ou Cyberpunk (exemple
parisien relevé), Brutalism.

Institut, spa, bien-être : Soft UI Evolution, Nature Distilled, Organic Biophilic,
Editorial Grid. À éviter : néon, dark mode, animations dures (anti-patterns notés par
ui-ux-pro-max pour ce secteur).

Artisan, producteur, épicerie : Nature Distilled, Anti-Polish, Vintage Analog,
Editorial Grid, Organic Biophilic (alimentaire bio).

Fleuriste : Organic Biophilic, Nature Distilled.

Services à domicile (plombier, électricien, serrurier) : Flat Design, Minimalism &
Swiss. Priorité à la confiance : contact d'urgence visible, certifications, prix clairs.
Pas de style spectaculaire.

Boutique avec objets à montrer : Editorial Grid ou Minimalism. 3D Product Preview
seulement si un objet précis le justifie et que le poids est maîtrisé.

## Tableau des styles
Groupe de recommandation (jugement de ce skill) :
- PME : à proposer par défaut pour un petit commerce.
- Précaution : utilisable, mais le risque est à traiter dans le plan.
- App ou agence : documenté, à ne pas proposer par défaut à un commerce local.

Risque d'accessibilité, coût de performance et usage mobile sont repris tels quels du
jeu de données ui-ux-pro-max (colonnes Accessibility, Performance, Mobile-Friendly).

| Style | Groupe | A11y | Perf | Mobile |
|---|---|---|---|---|
| Anti-Polish / Raw, Sketch | PME | bas | bas | ok |
| Nature Distilled | PME | bas | bas | ok |
| Vintage Analog / Retro Film | PME | bas | bas | ok |
| Organic Biophilic | PME | bas | bas | ok |
| Editorial Grid / Magazine | PME | bas | bas | ok |
| Minimalism & Swiss | PME | bas | bas | ok |
| Flat Design | PME | bas | bas | ok |
| Soft UI Evolution | PME | bas | bas | ok |
| Neubrutalism | PME | bas | bas | ok |
| Dark Mode (OLED) | PME | bas | bas | ok |
| Vibrant & Block-based | Précaution | moyen | bas | ok |
| Brutalism | Précaution | bas | bas | conditionnel |
| Bauhaus | Précaution | moyen | bas | ok |
| Memphis | Précaution | moyen | bas | ok |
| Retro-Futurism / Y2K | Précaution | haut (Retro-Futurism), moyen (Y2K) | moyen | conditionnel |
| Cyberpunk UI | Précaution | bas | moyen | conditionnel |
| Exaggerated Minimalism | Précaution | bas | bas | ok |
| Glassmorphism | Précaution | moyen | bas | ok |
| Aurora UI | Précaution | moyen | bas | ok |
| Bento Box Grid | Précaution | bas | bas | ok |
| Claymorphism | Précaution | moyen | bas | ok |
| E-Ink / Paper | Précaution | bas | bas | ok |
| Pixel Art | Précaution | moyen | bas | ok |
| Kinetic Typography | Précaution | haut | moyen | ok |
| Motion-Driven | Précaution | moyen | bas | ok |
| Tactile Digital | App ou agence | moyen | bas | ok |
| Dimensional Layering | App ou agence | haut | bas | ok |
| Neumorphism | App ou agence | haut | bas | ok |
| Gen Z Chaos / Maximalism | App ou agence | haut | haut | conditionnel |
| Parallax Storytelling | App ou agence | haut | haut | déconseillé |
| 3D & Hyperrealism | App ou agence | haut | haut | déconseillé |
| Skeuomorphism | App ou agence | bas | haut | déconseillé |
| 3D Product Preview | App ou agence | bas | haut | conditionnel |
| AI-Native UI | App ou agence | bas | bas | ok |

## Principes, pas des rendus
Accessible & Ethical, Inclusive Design, Micro-interactions et Zero Interface décrivent
une manière de construire, pas une apparence. Ils s'appliquent à toute direction
retenue. Interactive Cursor, Spatial UI, Liquid Glass, Voice-First, les tableaux de bord
et les styles mobile-only ne sont pas couverts : pas pertinents pour une vitrine locale
ou non examinés.

## Mouvement (pour le côté « waouh » sans lourdeur)
- Une seule animation d'entrée soignée dans le hero, pas une par section.
- Retours visuels sur les gestes utiles : ajout au panier, filtre, ouverture d'un volet.
- Respecter `prefers-reduced-motion` : aucune animation non essentielle si activé.
- Animer `transform` et `opacity` seulement, mesurer avant de garder.
- Le texte ne doit jamais dépendre d'une animation pour être lisible.

## Sources et limites
Lues pour ce fichier (2026-11-24) :
- Uxomnia, « 14 styles UI pour choisir le bon design de site web » (maj 2026-09-05).
- ui-ux-pro-max-skill (MIT), `styles.csv` (89 lignes dont 51 actives, lu en entier),
  `products.csv`, `colors.csv`, `typography.csv`, `ui-reasoning.csv` (lus en partie).
- Méléciano, ouvert dans un navigateur et manipulé.

Non exploitées : lafabriquedunet.fr (refus 403), refs.gallery (étiquettes vues,
orientées agences et SaaS, aucune pour commerces locaux), kimi.ai (page commerciale).

Limites à garder en tête : aucune référence de sites n'a été vue rendue par un humain
ou un navigateur. Les agents de recherche ont lu des galeries, des articles et du texte
de pages. Chaque fiche dit d'où vient l'affirmation de style. Les groupes PME,
Précaution, App ou agence sont un jugement de ce skill, pas une donnée des sources.
La recherche a trouvé très peu de PME locales pour ces styles : la majorité des
exemples sont des marques, des agences ou des produits.

## Ajouter une direction
Append-only. Une direction passe de « candidate » à « éprouvée » seulement après usage
sur un vrai projet, avec le piège rencontré. Toute référence ajoutée porte son URL, son
code HTTP vérifié et la source de l'affirmation de style.
