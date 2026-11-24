# Fiches de styles et références

Complète `styles.md`. Lire seulement les fiches des 2 ou 3 directions retenues.

Statut des références, relevé le 2026-11-24 (toutes répondaient HTTP 200 sauf mention) :
- code : l'affirmation de style repose sur le code ou le texte de la page lu par un agent
- galerie : l'affirmation vient d'une galerie ou d'un article (Awwwards, Webflow, One
  Page Love, siteinspire, HubSpot, etc.), pas confirmée sur la page
- Aucune référence n'a été vue rendue. À regarder dans un navigateur avant de s'en
  inspirer. Jamais de copie, seulement de l'inspiration.
- PME : petite entreprise locale. Marque : grande marque ou produit. Agence : studio.
- « Aucune » signifie que la recherche n'a rien trouvé de vérifié, pas que rien n'existe.

Pour chaque fiche : traits et conseils du jeu de données ui-ux-pro-max (« Best for »,
« Do not use for ») en abrégé, puis le piège relevé sur de vrais sites.

## A. Chaleureux, artisanal, imprimé (groupe PME)

### Anti-Polish / Raw, Sketch hand-drawn
Traits : dessiné à la main, collage, textures scannées, imperfection, papier kraft
(#C4A77D), noir feutre. Sketch hand-drawn : coins irréguliers, bordure pleine ou
pointillée, ombre décalée dure, légère rotation des cartes.
Convient : portfolios, marques indépendantes, produits faits main. Éviter : fintech,
santé, administration.
Piège : la typo dessinée devient illisible sous 16 px ou sur texture ; les collages sont
lourds (WebP optimisé, vrai texte en texte).
Références :
- meleciano.fr, pizzeria, PME, Plumelec. Observé en navigateur (typo condensée dessinée,
  crème et vert, bordures en pointillés, lignes de prix à points de conduite). Meilleure
  référence de ce fichier pour un fast-food. Statut : manipulé.
- seated.nyc, agence culinaire, New York. Awwwards : « collage, hand-drawn elements,
  and typography ». Statut : galerie (page Awwwards lue).
- scoutgraphics.com, portfolio. One Page Love tag hand-drawn. Statut : galerie.
- restaurant-lemoderne.fr, restaurant, Montélimar, PME. Un vieil article le dit
  « scrapbook » mais le texte de la page ne le montre pas. À regarder, douteux.

### Nature Distilled
Traits : terracotta #C67B5C, sable #D4C4A8, argile #B5651D, crème #F5F0E1, grain léger,
ombres douces, parallax discret.
Convient : bien-être, artisanat, alimentaire bio, spa, déco. Éviter : tech, nightlife,
finance.
Piège : sable et beige avec texte gris ou fauve = contraste insuffisant ; un bouton
terracotta sur crème tombe souvent sous 4,5:1. Calculer.
Références :
- beevrac.fr, vrac zéro déchet, Strasbourg, PME. Icônes illustrées par catégorie, ton
  local et bio. Statut : galerie (Awwwards) + texte lu. Palette non vérifiée.
- chambelland.com, boulangerie bio sans gluten, Paris. Un article décrit un site propre
  avec une histoire illustrée. Statut : galerie. Palette non vérifiée.
- kanalondon.com, atelier céramique, Londres. Charte terracotta et sauge annoncée par une
  source secondaire. Statut : non vérifié, texte minimal.

### Vintage Analog / Retro Film
Traits : grain, polaroid, couleurs délavées (crème #F5E6C8, sépia, sarcelle), fondus,
fuites de lumière. Dataset : convient aux cafés, vinyle, photo.
Piège : grain en pleine page et gros JPEG ralentissent le chargement et bandent sur
mobile ; couleurs délavées = texte peu contrasté.
Références :
- sugarfirepie.com, boutique de tartes, Missouri, PME. Le texte annonce un « 50's motif »,
  lettrine illustrée. Statut : code (texte) + article HubSpot.
- negatifplus.com, laboratoire photo argentique, Paris. Le métier est confirmé, le design
  du site ne l'est pas. Statut : à regarder.
- harvardfilmarchive.org, cinéma. Cité par des articles (2020) pour son palette
  classique. Statut : galerie, design peut avoir changé.

### Organic Biophilic
Traits : formes arrondies (16 à 24 px), courbes organiques, verts, terre, SVG fluides.
Convient : bien-être, durable, éco, bio. Éviter : tech, jeux, industriel, urbain.
Piège : blobs et verts doux font perdre du contraste ; vert sur vert échoue AA ;
beaucoup de SVG décoratif pèse sur mobile.
Références :
- atera.spa, hammam et sauna, Glasgow. Texte rooted nature, listé siteinspire. Statut :
  texte lu, formes non vérifiées.
- luomu.fi, info bio, Finlande. One Page Love tag organic. Statut : galerie.
- patagonia.com, marque. Cité par un article pour textures nature. Pas une PME.
- Aucune référence française vérifiée.

### Editorial Grid / Magazine
Traits : grille asymétrique, typo éditoriale, citations, lettrines, grandes images.
Dataset : news, blogs, magazines ; à éviter pour catalogues e-commerce.
Piège : grille asymétrique et gros titres s'effondrent mal sur mobile (orphelins,
chevauchements) ; citations dupliquées dans le DOM gênent les lecteurs d'écran.
Références :
- charles.fr, luminaires en bronze d'art, Aubervilliers. Ton éditorial, savoir-faire.
  Statut : galerie (siteinspire), grille non confirmée.
- kinfolk.com, magazine. Référence citée par Creative Bloq. Statut : galerie. Marque.
- stripe.press, éditeur de livres. Statut : galerie.

### E-Ink / Paper
Traits : blanc cassé #FDFBF7, encre #1A1A1A, mat, grain, transitions nettes sans fondu.
Convient : lecture, journaux, slow living.
Piège : blanc cassé et gris fin = élégant mais insuffisant en contraste ; ombres et
animations trahissent le mat ; sans plan sombre, éblouissant la nuit.
Références :
- berryreader.com, application de lecture. Modes Papier, Crépuscule, Encre avec réglage de
  grain. Statut : code (texte).
- katrinemehl.com, stratège danoise. Texte narré autour du papier. Statut : texte + galerie.
- Aucune référence française, aucune PME.

## B. Sobre et structuré (groupe PME)

### Minimalism & Swiss
Traits : blanc, noir, grille 12 colonnes, sans empattement, hiérarchie nette, rayon 0.
Dataset : applications pro, SaaS ; à éviter pour univers ludiques ou créatifs.
Piège : le minimalisme cache les affordances (nav minuscule) et, pour un commerce local,
noie ce que l'on cherche (horaires, adresse, téléphone) dans le blanc.
Références :
- experimentaljetset.nl, studio de design, Pays-Bas. Statut : galerie / article.
- albersfoundation.org, fondation. Statut : galerie (siteinspire).
- demandespeciale.ca, studio, Montréal. Statut : galerie (minimal.gallery).
- Aucune PME, aucune référence en France.

### Flat Design
Traits : aplats, pas d'ombres, palette de 4 à 6 couleurs, icônes simples. Dataset :
convient aux sites corporate et services. Piège : peu d'affordance (boutons qui ne
ressemblent pas à des boutons), look « illustrations de stock » générique.
Références :
- betterbooch.com, kombucha. Article Shopify : flat 2.0 avec dégradés et mouvement.
  Statut : galerie.
- dolox.com. Statut : galerie. Aucune référence française, aucune PME locale.

### Soft UI Evolution
Traits : ombres plus douces que le flat, plus claires que le neumorphisme, pastels à
contraste amélioré (#87CEEB, #FFB6C1, #90EE90), focus visible. Dataset : bien-être,
outils modernes.
Piège : dire « doux » avec un contraste de 1,2:1. L'évolution consiste à garantir AA,
donc bordures et texte plus foncé derrière les ombres douces.
Références : aucune retenue (la seule trouvée concerne l'interface d'Apple, pas un site).
Style documenté dans des catalogues, pas dans des galeries de sites.

## C. Graphique et audacieux

### Neubrutalism (groupe PME)
Traits : bordures noires 3 px, ombres décalées dures (4px 4px 0 #000), aplats vifs
(#FFEB3B, #FF5252, #2196F3), coins 0, typo grasse.
Dataset : Gen Z, startups, studios ; à éviter pour luxe, finance, santé.
Piège : jaune sur cyan ou texte pâle sur aplat saturé échoue au contraste ; ombres dures
et 4 couleurs saturées fatiguent et enterrent l'appel à l'action.
Références :
- curry.cafe, restaurant indien, Northcote, PME. Une liste de sites néo-brutalistes le
  cite. Seul le titre de page a été lu. Statut : galerie, à regarder.
- rozebunker.nl, fabricant de sirops, Pays-Bas, PME. Même liste. Statut : galerie.
- gumroad.com, marque. Plusieurs blogs citent bordures épaisses et gros titres ; une
  source dit que les ombres dures n'y sont plus. Statut : galerie, partiellement douteux.

### Brutalism (précaution)
Traits : brut, polices par défaut, bordures visibles, asymétrie, 0 px, transitions
instantanées. Dataset : portfolios, médias ; à éviter côté client grand public pro.
Piège : texte dense sans hiérarchie et cibles minuscules rendent le site pénible sur mobile.
Références (galerie brutalistwebsites.com, rien vérifié visuellement) :
- typelab.fr, fonderie typographique, France. Thème Shopify peu modifié d'après le texte.
- nouvelle-etiquette.fr et charlesvilla.fr, France. Aucune PME vérifiée.
- drudgereport.com et craigslist.org : classiques cités.

### Bauhaus, Memphis, Vibrant & Block-based, Gen Z Chaos (précaution ou app)
- Bauhaus : primaires #D02020 #1040C0 #F0C020, ombres dures, 0 ms. Piège : dominante
  bleue sur de la nourriture = froid ; typo géométrique fine illisible sur aplat saturé.
  Références : bauhaus-dessau.de (fondation, galerie), page Webflow de favilla-studio
  (vitrine, pas le site vivant). Aucune PME.
- Memphis : motifs, triangles, gribouillis. Piège : blocs de texte inclinés illisibles,
  garder un fond neutre pour le texte. Référence : memphis.it (marque, Awwwards).
- Vibrant & Block-based : gros blocs, typo 32 px et plus. Dataset : à éviter pour finance
  et santé. Piège : couleur forte sans zone de repos = fatigue ; texte blanc sur jaune ou
  orange échoue. Référence : cravburgers.shop (concept de burgers, pas un commerce réel).
  Aucune PME, aucun site français.
- Gen Z Chaos / Maximalism : stickers, collage. Piège : couches qui cachent la
  navigation et assets lourds. Référence : meowwolf.com (lieu immersif, galerie).

## D. Sombre, néon, rétro-tech (précaution)

### Dark Mode (OLED)
Traits : noir #000 ou #121212, marine #0A0E27, accents vifs, lueur légère.
Piège : noir pur et blanc pur provoquent du halo ; accent saturé en petit texte échoue.
Préférer un noir cassé et tester l'accent à 4,5:1.
Références :
- tigerbar.ca, bar à cocktails, Québec, PME, site en français. Jetons CSS marine
  #080331, noir #1b1d1d, accents rose et orange lus dans le code. Statut : code + galerie.
  Seule PME avec preuve de code de tout ce fichier.
- clickable.agency, wantedfornothing.com : agences, liste DesignRush. Statut : galerie.

### Retro-Futurism / Y2K, Cyberpunk UI
Traits : néon, chrome, scanlines, glitch. Dataset : risque d'accessibilité haut pour
Retro-Futurism.
Piège : dégradés chrome et polices bitmap nuisent au texte courant ; garder ces polices
pour les titres. Lueurs et glitch sur du texte, scintillement : sensibilité au mouvement ;
WebGL lourd sur mobile moyen.
Références :
- chrometattooparis.com, salon de tatouage, Paris, PME. Cité par Webflow et Awwwards
  (2021) pour son univers rétro-futuriste et cyberpunk. Statut : galerie. Seule PME
  française dans ces styles.
- pashaink.com, studio de tatouage. Chrome multicolore selon un article Webflow.
- poison.studio, studio. Même article.

### AI-Native UI (app ou agence)
Interface conversationnelle, texte en flux. Aucune PME trouvée : motif de produit SaaS.
Piège : un chat qui cache les vraies infos du commerce (horaires, prix, adresse) et un
texte en flux qui fait sauter la mise en page. Références : satisfilabs.com et landbot.io
(SaaS, preuve de style faible).

## E. Typographie et mouvement (précaution)

### Kinetic Typography, Exaggerated Minimalism
Traits : titres surdimensionnés, très grande marge blanche, un seul accent (Exaggerated),
texte animé au scroll (Kinetic).
Piège : texte surdimensionné qui déborde ou coupe les mots sur mobile ; horaires,
adresse et appel à l'action poussés sous la ligne de flottaison ; mouvement nécessaire
pour lire le texte sans repli `prefers-reduced-motion`.
Références (aucune PME, aucune preuve de rendu) :
- playgroundparis.com, studio de design graphique, Paris. Statut : galerie (HTMLBurger).
- charlielemaignan.com, portfolio, Paris. Même article.
- minimalwim.com, hommage à Wim Crouwel, Pays-Bas. Même article.
- obys.agency : agence, une seule affirmation indirecte.

### Motion-Driven, Parallax Storytelling
Dataset : Motion-Driven convient aux portfolios et récits ; Parallax est déconseillé sur
mobile, risque d'accessibilité haut, mauvais pour le SEO.
Piège : scroll détourné qui casse les ancres et le bouton retour ; contenu injecté au
scroll invisible pour les robots ; vestibulaire sans repli de mouvement réduit.
Références :
- francetv Le Dernier Gaulois, documentaire interactif, France (Awwwards, parallax).
- explore.ownprimland.com, resort : plus proche d'un commerce, survol 3D du terrain.
- villacanopee.ca (étiquettes scroll, gsap, parallax chez Awwwards).
- shopify.com/editions/spring2026 : marque.

## F. Doux, profondeur, 3D (précaution ou app)

### Glassmorphism, Aurora UI, Bento Box Grid, Claymorphism
- Glassmorphism : flou d'arrière-plan 10 à 20 px. Piège : flou sur photo chargée détruit le
  contraste et coûte cher sur mobile bas de gamme ; prévoir une teinte de repli.
  Références : lovi.care (soin de la peau, code : environ 24 règles backdrop-filter, preuve
  la plus solide). bonbouquet café à Paris (thehungryfamily.com/bon-bouquet-cafe) existe
  mais l'effet verre n'y est pas confirmé.
- Aurora UI : dégradés fluides. Piège : dégradés animés = batterie et bandes de couleur ;
  texte blanc sur zones claires illisible ; prévoir un repli statique.
  Références : stripe.com (marque, code : dégradés), ohyogawebflow.webflow.io (studio de
  yoga, adresse de prévisualisation, pas un domaine définitif).
- Bento Box Grid : cartes modulaires. Piège : tuiles de même poids avec texte minuscule ;
  sur mobile la grille devient une longue colonne et l'asymétrie disparaît. Texte court.
  Références : stripe.com (classes bento dans le code), greenly.earth (France, Awwwards
  Bento), euveka.com (Awwwards Bento). Aucune PME.
- Claymorphism : 3D doux, bordures épaisses, 16 à 24 px. Dataset : éducation, enfants ;
  à éviter pour services formels. Piège : images 3D lourdes, pastel sur pastel.
  Références : elementary.mu (agence, Awwwards « clay morphic »), horizon.meta.com.

### Neumorphism, Dimensional Layering, Tactile Digital (app ou agence)
- Neumorphism : risque d'accessibilité haut dans le jeu de données. Piège : contraste très
  faible, boutons qui ne ressemblent pas à des boutons. Références : creatsy.be
  (agence belge), solomid.tech (portfolio), tirés de galeries, rendu non confirmé.
- Dimensional Layering : élévation, z-index. Piège : cartes empilées et ombres coûtent en
  peinture et saccadent sur mobile. Référence : shopify.com/editions/spring2026. Gelato La
  Boca (glacier) a répondu 403 : existence non confirmée.
- Tactile Digital : boutons gélatine, pression enfoncée. Piège : animation de ressort sans
  `prefers-reduced-motion`. Référence : duolingo.com (boutons qui s'enfoncent, sources
  tierces).

### 3D & Hyperrealism, Skeuomorphism, 3D Product Preview, Pixel Art
- 3D & Hyperrealism : WebGL. Déconseillé sur mobile. Piège : modèles lourds, pas d'image de
  repli, contenu canvas invisible pour SEO et lecteurs d'écran.
  Références : oryzo.ai, edolus.com, immersive-g.com (studio parisien). Aucune PME.
- Skeuomorphism : textures réalistes, déconseillé sur mobile. Piège : poids des textures,
  motifs répétés visibles. Références faibles : play.date, victorialavine.com.
- 3D Product Preview : produit rotatif. Piège : modèles de plusieurs Mo chargés d'emblée,
  le glisser capture le scroll au tactile. Référence : play.date (lien vers vue 3D).
- Pixel Art : Piège : image lissée floue sans `image-rendering: pixelated`, police pixel
  illisible en texte courant. Références : stardewvalley.net, inmostgame.com,
  beigeforce.com (jeux). Un café-arcade existe à Pau mais n'a pas de site officiel.

## Non retenues
Références non fiables, écartées : makemepulse.com, locomotive.ca, ia.net (affirmation
tirée de la connaissance de l'agent, pas lue), mistral.ai (aucune source de style),
apple.com pour Soft UI (concerne les interfaces d'OS), meedio.com (injoignable),
adlotto.com (mort), etablissements.studio, aesop.com, vitra, cartier (403 : bloquent les
robots, peut-être en ligne). Dataset ui-ux-pro-max : certaines lignes (Neubrutalism,
Organic, Editorial, Bento, Memphis) ont été lues en partie par résumé.
