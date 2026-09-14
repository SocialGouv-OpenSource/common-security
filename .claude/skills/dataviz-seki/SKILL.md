---
name: dataviz-seki
description: Restituer les résultats d'un audit (registre de risques, cartographie de données) en une page HTML autonome et imprimable — cartes chiffres-clés, barres d'état empilées, tableau de findings coté, échelle de gravité — avec des couleurs qui portent un sens (gravité/état), au format « registre Seki ». Use when visualizing a risk register, an audit summary, or a data map as a shareable printable page. S'appuie sur GUIDELINES.md (cotation) et se met en page avec dsfr-docs.
---

# Restituer un audit au format « registre »

Objectif : une page HTML **autonome, imprimable, lisible en réunion**, où les couleurs = **sens** (gravité,
état) et non décoration. Le gabarit historique est le « registre Seki » (DomiFa) ; les briques ci-dessous en
sont extraites et sont réutilisables telles quelles. Mise en page : skill `dsfr-docs`. Cotation : `GUIDELINES.md`.

> Rappel : ce repo contient le **gabarit** (méthode), jamais un registre **rempli** de findings réels — ça reste
> dans l'espace privé de l'équipe.

## Vocabulaire visuel (4 briques)

### 1. Cartes chiffres-clés (`.stat`)
Grille `fr-grid-row--gutters` de colonnes ; bordure haute colorée par sévérité, icône, valeur, libellé.
```css
.stat{height:100%;padding:1.25rem;background:var(--background-default-grey);
  border:1px solid var(--border-default-grey);border-top:4px solid var(--c)}
.stat--error{--c:var(--border-plain-error);--ci:var(--text-default-error)}
.stat--success{--c:var(--border-plain-success);--ci:var(--text-default-success)}
.stat--info{--c:var(--border-plain-info);--ci:var(--text-default-info)}
.stat--grey{--c:var(--border-plain-grey);--ci:var(--text-mention-grey)}
.stat__valeur{font-size:2.75rem;font-weight:700;line-height:1;color:var(--text-title-grey)}
```
```html
<div class="stat stat--error">
  <span class="stat__icone fr-icon-alert-line" aria-hidden="true"></span>
  <p class="stat__valeur">7</p><p class="stat__libelle">Findings ouverts</p>
  <p class="stat__sous">dont 2 critiques</p>
</div>
```

### 2. Barre d'état empilée (`.barre-etat` + `.seg`)
Une barre, un segment par catégorie, largeur ∝ compte, légende à puces. Montre une répartition (par gravité
P1…P4 ; par état ; par source d'outil). `role="img"` + `aria-label` décrivant la répartition.
```css
.barre-etat{display:flex;gap:2px;height:2.25rem;border-radius:.25rem;overflow:hidden}
.seg{display:flex;align-items:center;justify-content:center;min-width:1.5rem;color:#fff;font-size:.75rem;font-weight:700}
```

### 3. Tableau de findings (`fr-table fr-table--multiline`)
Avec `<caption class="fr-sr-only">`. Colonnes : id, intitulé, **domaine**, **gravité** (`fr-badge`),
**atteignabilité**, **état** (`fr-badge`), `fichier:ligne`, correctif. Une ligne = un finding vérifié.

### 4. Échelle de gravité (`.echelle__niveau`)
Un bloc explicatif par niveau (Critique/Élevé/Modéré/Faible) rappelant déclencheur + délai — pour que le lecteur
comprenne la cotation. Reprendre les définitions de `GUIDELINES.md`.

## Couleurs = sens → token DSFR (jamais de `#hex`)

| Sens | Token |
|---|---|
| Critique / P1 / actif | `--background-flat-error` · `--text-default-error` |
| Élevé / partiel / P2 | `--background-flat-warning` |
| À vérifier / hors-code | `--background-action-high-yellow-tournesol` (texte foncé) |
| Corrigé | `--background-flat-success` · `--text-default-success` |
| Infirmé / info / P3 | `--background-flat-info` · `--text-default-info` |
| Accepté / neutre / P4 | `--text-mention-grey` · `--border-plain-grey` |
| Sources croisées (par outil) | `--background-action-high-blue-france` / `-purple-glycine` / `-green-emeraude` |

## Brancher les données

- **Registre de risques** : findings cotés issus de `secu-analyse-renforcee` (P1…P4 + état + atteignabilité +
  `fichier:ligne`).
- **Cartographie RGPD** : issue de `rgpd-data-mapping` — mapper la **sensibilité** sur la sévérité (critique =
  art. 9/vulnérable, élevée = identifiants, modérée = connexion, faible = énum) ; barres = répartition par
  catégorie/table.
- Page **pilotée par données** : petit tableau JS (`const findings = [...]`) puis `.map` → un chiffre se corrige
  à un seul endroit.

## Impression & confidentialité

- `@media print` : masquer `.no-print`/header/footer, `print-color-adjust: exact`, `@page{size:A4}`.
- Bandeau **CONFIDENTIEL** + rien de sensible (valeurs, secrets, PII) : agréger/anonymiser. Le rendu rempli ne
  vit **pas** dans ce repo.
