---
name: design-rapport
description: Donner à un livrable d'audit (rapport de findings, feuille de route, page de synthèse) un rendu moderne, lisible et « au goût du jour » en DSFR — hero, tuiles KPI, cartes de finding, cotation visuelle, rythme vertical, page imprimable. Use when the base skeleton looks too plain, when producing or restyling an audit report / dashboard / synthesis page, or whenever a deliverable needs to look polished rather than a bare HTML table. S'appuie sur dsfr-docs (squelette) et dataviz-seki (registre de risques).
---

# Design des rapports d'audit (DSFR, moderne et lisible)

Objectif : qu'un livrable ne ressemble pas à un tableau HTML brut. On reste **100 % DSFR** (composants + tokens,
zéro `#hex`), mais on **compose** : hero, tuiles, cartes, hiérarchie claire, respiration. Ordre des skills :
`dsfr-docs` (squelette + règles) → **`design-rapport`** (mise en forme) → `dataviz-seki` (viz du registre).

## Les 6 leviers qui font la différence

1. **Un hero, pas un `<h1>` sec.** Bloc d'ouverture avec fond `var(--background-alt-blue-france)`, coins
   arrondis, badges de contexte, titre + accroche `fr-text--lead`, groupe de boutons.
2. **Tuiles KPI en tête.** 3–4 chiffres clés (nb de findings, P1, % corrigé…) en `fr-grid-row--gutters` →
   effet « tableau de bord ».
3. **Cartes plutôt que lignes** pour les objets qu'on parcourt (skills, findings d'une même famille) :
   `fr-card` en grille responsive, hauteur égale.
4. **Cotation visuelle** : la gravité est un `fr-badge` coloré par **token** (voir table ci-dessous), pas du
   texte. État = `fr-tag`.
5. **Rythme vertical** : `fr-mb-5w` entre sections, `fr-callout`/`fr-alert` pour respirer, un seul niveau
   d'info par bloc.
6. **Sobriété** : 2 couleurs d'accent max en plus du bleu France ; icônes `fr-icon-*` `aria-hidden`, jamais
   d'emoji dans les titres.

## Cotation → tokens & composants (cohérent avec GUIDELINES.md)

| Gravité | Badge | État | Tag |
|---|---|---|---|
| P1 — Critique | `fr-badge fr-badge--error` | actuel | `fr-tag` |
| P2 — Élevé | `fr-badge fr-badge--error fr-badge--sm` (ou `--warning`) | partiel | `fr-tag` |
| P3 — Modéré | `fr-badge fr-badge--warning` | corrigé | `fr-tag fr-tag--dismiss`… |
| P4 — Faible/info | `fr-badge fr-badge--info` | infirmé / accepté | `fr-tag` |

Pour une jauge ou une barre d'état, réutiliser les briques `.stat` / `.barre-etat` de `dataviz-seki` (tokens
`--background-flat-error`… uniquement).

## Snippets prêts à coller

### Hero
```html
<div class="hero fr-p-4w fr-p-md-6w fr-mb-5w">
  <ul class="fr-badges-group fr-mb-2w">
    <li><span class="fr-badge fr-badge--blue-cumulus">Projet · cible repo@commit</span></li>
  </ul>
  <h1 class="fr-mb-1w">Rapport d'audit — &lt;projet&gt;</h1>
  <p class="fr-text--lead">Synthèse des findings, cotation et feuille de route.</p>
</div>
```
```css
.hero { background: var(--background-alt-blue-france); border-radius: 1rem; }
```

### Tuile KPI
```html
<div class="fr-col-6 fr-col-md-3"><div class="kpi">
  <span class="kpi__num">4</span><p class="kpi__lab">findings P1</p>
</div></div>
```
```css
.kpi { background: var(--background-default-grey); border: 1px solid var(--border-default-grey);
       border-radius: .75rem; padding: 1.25rem 1.5rem; height: 100%; }
.kpi__num { display:block; font-size:2.25rem; line-height:1.1; font-weight:700; color: var(--text-active-blue-france); }
.kpi__lab { color: var(--text-mention-grey); margin: 0; }
```

### Carte de finding
```html
<div class="fr-col-12 fr-col-md-6">
  <div class="fr-card fr-card--no-arrow" style="height:100%">
    <div class="fr-card__body"><div class="fr-card__content">
      <div class="fr-card__start"><ul class="fr-badges-group">
        <li><span class="fr-badge fr-badge--error">P1</span></li>
        <li><span class="fr-badge fr-badge--sm">injection</span></li>
      </ul></div>
      <h3 class="fr-card__title">Titre du finding</h3>
      <p class="fr-card__desc"><strong>Ce qui est vérifié</strong> … <strong>Ce que ça expose</strong> …
        <strong>Correctif</strong> …</p>
      <p class="fr-card__detail fr-icon-map-pin-2-line">fichier:ligne</p>
    </div></div>
  </div>
</div>
```

## Structure recommandée d'un rapport

1. **Hero** (cible, date, périmètre) + **tuiles KPI** (total, P1/P2, corrigés).
2. **Synthèse** en `fr-callout` (posture en 3 lignes).
3. **Findings** : cartes ou `fr-table--multiline`, triés P1→P4 ; un constat = *vérifié / expose / correctif*.
4. **Feuille de route** : `fr-table` ou `fr-stepper`, quick wins isolés.
5. **Couverture & limites** : ce qui n'a pas été regardé (registre `security-audit`).

## Garde-fous

- **100 % DSFR + tokens** : aucune couleur `#hex`, aucune marge maison (utilitaires `fr-mb-*w`).
- JS DSFR (`dsfr.module.min.js`) **seulement** si menu/onglets/accordéon/modale.
- RGAA : un seul `<h1>`, `<caption>` + `scope` sur les tableaux, icônes `aria-hidden`, contrastes par défaut.
- **Confidentialité** : un rapport rempli est un **résultat** (findings, `fichier:ligne`) → espace privé de
  l'équipe, jamais dans ce dépôt. Ici on ne versionne que le **gabarit**.
