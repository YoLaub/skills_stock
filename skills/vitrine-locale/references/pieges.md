# Pièges connus — vitrine locale Astro

Fichier append-only : ajouter chaque nouveau piège sous sa section, dater.

## Astro / Tailwind (2026-07, projets en-cas-2-faim, sagefemmevannes)
- npm `allow-scripts` bloque les postinstall (esbuild, sharp) → build KO tant
  qu'on n'a pas `npm approve-scripts esbuild sharp` (+ `fsevents` sur macOS) puis
  `npm rebuild`. Vérifier après tout install.
- Tailwind v4 : plus de `tailwind.config.js` ; config CSS-first via `@theme` dans
  le CSS + plugin `@tailwindcss/vite` dans `astro.config`.
- Content Collections : schéma Zod dans un fichier à part (`src/lib/*.schema.ts`),
  importé depuis `zod` — pas `astro:content` (module virtuel non résolvable en
  Vitest) — testable en unitaire ET réutilisé par `content.config.ts`.
- `npm create astro@latest .` refuse un dossier non vide (CLAUDE.md, assets déjà
  présents) → scaffolder dans un sous-dossier temporaire puis fusionner les
  fichiers à la racine, supprimer le `CLAUDE.md`/`AGENTS.md` générés si un
  CLAUDE.md du projet existe déjà.
- La version stable d'Astro change vite : vérifier `npm view astro version`
  avant de scaffolder plutôt que de supposer une version d'un projet précédent
  (constaté 2026-07 : v5 supposée dans un cadrage initial, v7 réellement
  installée — `src/content.config.ts` reste le bon emplacement de config des
  collections, vérifié dans les sources livrées après install).
- E2E d'un site statique = `astro build` + un script Node qui grep le HTML de
  `dist/` (CTA, coordonnées, JSON-LD, catégories attendues) ; testable sans
  navigateur.
- Intl fr-FR : formatage des prix via `Intl.NumberFormat('fr-FR', {style:
  'currency', currency: 'EUR'})`, jamais une chaîne écrite à la main (espace
  insécable différent d'un espace normal, le test doit matcher `\s` pas un
  caractère précis).
- Frontmatter YAML : une valeur contenant « : » doit être quotée, sinon
  gray-matter/js-yaml lève « incomplete explicit mapping pair ».

## Astro / tests / outillage (2026-11, projet meleciano)
- Astro 7.4.8 / Tailwind 4.3.5 / Vitest 5.1 : seul `fsevents` a demandé
  `npm approve-scripts` + `npm rebuild` ; sharp a fonctionné sans (optimisation
  d'images OK). Toujours vérifier avec un build réel.
- `vitest run` échoue s'il n'y a aucun test : `--passWithNoTests` tant que le
  premier test n'existe pas.
- Astro minifie `alt=""` en `alt` nu dans le HTML. Un E2E qui cherche `alt=""`
  échoue sur une sortie correcte : tester `\salt(=""|(?=[\s>]))`.
- Heure d'ouverture : toujours `Intl.DateTimeFormat` avec `timeZone`, jamais
  `getDay()`/`getHours()` (dépendent de la machine du visiteur). Tester avec des
  instants UTC fixes en heure d'hiver ET d'été.
- Polices : `@fontsource-variable/<nom>` + `--font-display` dans `@theme` (pas de
  requête Google Fonts). Seul le sous-ensemble latin se charge (unicode-range).
- Vérif mobile : `resize_window` de l'extension Chrome ne change pas le viewport
  de la capture ; utiliser Playwright (`browser_resize` + `evaluate` sur
  `innerWidth`) et contrôler `scrollWidth > innerWidth`.
- Lighthouse : `npx lighthouse@latest <url> --only-categories=... --output=json`
  sur `astro preview`, mobile par défaut, `--preset=desktop` pour le bureau.
- Images de commerce (logo, bannière) : dossier `assets-source/` hors git ; ne
  pas pousser avant accord du commerçant.
