---
name: dsfr-docs
description: Mettre en page un livrable d'audit (rapport, registre de risques, cartographie) en une page HTML autonome et imprimable au Design System de l'État (DSFR), via CDN, sans build. Use when producing the HTML rendering of an audit deliverable for a French public-sector project, or whenever a DSFR class, composant, icône ou token is needed. Fournit le squelette ; le vocabulaire visuel du registre est dans dataviz-seki.
---

# DSFR pour les livrables d'audit (page autonome imprimable)

Format cible : **un fichier HTML**, DSFR via CDN, imprimable A4, pas de build. Adapté aux projets publics
(design de l'État). Pour un projet non concerné par le DSFR, garder le même squelette avec sa charte.

Version DSFR : aligner sur celle du projet audité (`package.json` → `@gouvfr/dsfr`). À défaut, une version
récente stable (ex. **1.14.4**). Doc officielle : https://www.systeme-de-design.gouv.fr/. Si des clones locaux
du DSFR sont disponibles sur le poste, ils servent à lire un composant hors ligne.

## Squelette (à copier)

```html
<!doctype html>
<html lang="fr" data-fr-scheme="light">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Rapport d'audit — <projet></title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@gouvfr/dsfr@1.14.4/dist/dsfr/dsfr.min.css" />
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@gouvfr/dsfr@1.14.4/dist/utility/utility.min.css" />
  <!-- CONFIDENTIEL — livrable interne. Cible : <repo@commit>. Sources tracées en fichier:ligne. -->
  <style>
    /* CSS additionnelle minimale + briques dataviz-seki (.stat, .barre-etat, .seg…) */
    @media print {
      * { -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; box-shadow: none !important; }
      .no-print, .fr-header, .fr-skiplinks, .fr-footer { display: none !important; }
      @page { size: A4 portrait; margin: 1.4cm; }   /* landscape pour des slides */
    }
  </style>
</head>
<body>
  <header role="banner" class="fr-header no-print">…</header>
  <main id="contenu" role="main" class="fr-container fr-py-4w">…</main>
  <footer class="fr-footer no-print" role="contentinfo">…</footer>
  <!-- JS uniquement si accordéon / onglets / modale / menu : -->
  <script type="module" src="https://cdn.jsdelivr.net/npm/@gouvfr/dsfr@1.14.4/dist/dsfr.module.min.js"></script>
  <script nomodule src="https://cdn.jsdelivr.net/npm/@gouvfr/dsfr@1.14.4/dist/dsfr.nomodule.min.js"></script>
</body>
</html>
```

## Composants utiles pour un rapport d'audit

- Mise en avant : `fr-callout` (à retenir), `fr-highlight` (extrait de code), `fr-alert fr-alert--info`.
- Gravité / état / domaine : `fr-badge` (`--error`/`--warning`/`--success`/`--info`), `fr-tag`.
- Bandeau confidentialité : `fr-notice fr-notice--warning`.
- Findings : `fr-table fr-table--multiline` ; feuille de route : `fr-table` ou étapes `fr-stepper` ;
  regroupements : `fr-accordion` ; sommaire : `fr-summary` ; filtres par domaine : `fr-tabs` (charge le JS).

## Règles

- Un seul `<h1>` ; grille `fr-grid-row--gutters` / `fr-col-*` ; espacements `fr-mb-*w` `fr-py-*w` (pas de marge maison).
- Couleurs = **tokens** DSFR uniquement (`var(--text-default-error)`…), jamais de `#hex` — cohérent avec `dataviz-seki`.
- Icônes `fr-icon-*-line|fill` + `aria-hidden="true"`, pas d'emoji dans les titres.
- RGAA : `lang="fr"`, tableaux `<caption>` + `scope`, régions `aria-label`, contrastes DSFR par défaut.
- JS DSFR chargé **seulement** si un composant interactif est présent (impression, perfs).

## Confidentialité

Le HTML rempli est un **résultat** (findings, `fichier:ligne` du repo audité) → il reste dans l'espace privé de
l'équipe, **jamais** dans ce repo. Ici on ne versionne que le **gabarit** et la méthode.
