---
name: audit-multi-ia
description: Orchestrer plusieurs passes d'audit indépendantes (IA différentes + scanners SAST/dépendances/secrets) sur un repo, puis collecter, normaliser, croiser et dédoublonner leurs sorties avant le tri. Use when starting a code audit on a repo, when running several AI reviews or scanners and needing to reconcile their findings, or when deciding how much to trust a single tool's output. Enchaîne ensuite avec secu-analyse-renforcee (vérification & cotation) et GUIDELINES.md (critères).
---

# Balancer plusieurs IA (et outils) sur un repo

Le principe : **aucune source unique n'est fiable seule**. On lance plusieurs passes **indépendantes**, on
normalise leurs sorties dans un format commun, puis on croise. Un finding vu par plusieurs sources monte en
confiance ; un finding unique doit être vérifié à la main (skill `secu-analyse-renforcee`).

> Ce croisement est une phase du **`parcours-pentest`** (le playbook complet). Le style de chaque moteur et le
> routage sont dans **`MOTEURS-IA.md`**.

## Composer les passes (diversifier pour couvrir)

- **Plusieurs moteurs IA — chacun sa vision.** Utiliser des moteurs différents (**Claude, Codex, DeepSeek,
  Gemini**, et le pipeline **Seki**…) : ils ne voient pas les mêmes choses. Le **style propre** de chaque moteur
  et le **tableau de routage** (quel moteur pour quelle tâche) sont dans **`MOTEURS-IA.md`**. Varier aussi le
  **prompt** par passe (une « surface d'attaque / entrées », une « dépendances & chaîne d'appro », une « authz /
  logique métier », une « secrets & config »). Diversité de moteurs **et** de cadrage > répéter le même prompt.
- **Scanners déterministes** en parallèle des IA :
  - secrets : `gitleaks`, `trufflehog` ;
  - dépendances : `osv-scanner`, `npm/pnpm/yarn audit`, `pip-audit`, `trivy`, `grype` ;
  - SAST : `semgrep` (règles OWASP/langage), linters sécurité du langage ;
  - IaC/conteneurs : `trivy config`, `checkov`, `hadolint`.
- **Passe humaine ciblée** sur les zones à fort impact (auth, paiement, upload, endpoints admin).

Les IA trouvent la **logique** (atteignabilité, chaînage, métier) ; les scanners trouvent le **connu**
(CVE, secrets, motifs). Les deux sont complémentaires — d'où le « multi ».

## Orchestration à grande échelle — la vision cible

But affiché : **« lâcher X IA sur un repo » pour le démolir**, trouver les failles, et produire
automatiquement un **rapport + une feuille de route** de correctifs priorisés — reproductible sur **tous les
projets**. Aujourd'hui c'est manuel (méthode Seki) ; on l'industrialise progressivement.

Pour fan-out sur plusieurs dimensions ou plusieurs repos, un workflow multi-agents (un agent = un
moteur × une dimension, puis une passe de vérification par finding) est adapté — voir l'outil Workflow. Garder
chaque passe **indépendante** (pas de contamination d'un prompt/moteur à l'autre) pour que le croisement ait du
sens. Fixer une **cible** (repo@commit) commune à toutes les passes pour pouvoir comparer.

## Normaliser (format commun de finding)

Ramener chaque sortie (IA ou scanner) à une ligne comparable :

```
id · titre · domaine · fichier:ligne · déclencheur · source(s) · gravité brute · état
```

`domaine`, `gravité`, `état` suivent `GUIDELINES.md`. Conserver le lien vers la sortie brute de chaque outil
(hors de ce repo : c'est un résultat).

## Croiser & dédoublonner

1. **Regrouper** les findings qui décrivent le **même défaut** au **même endroit** (titres différents, même
   `fichier:ligne` / même dépendance) → un seul finding, sources cumulées.
2. **Marquer la confiance** : `croisé` (≥ 2 sources indépendantes) vs `unique`.
3. **Traiter les désaccords** : une source dit « corrigé », une autre « présent » → vérifier le code
   (déclaré ≠ exécuté). Le code tranche.
4. **Ne pas jeter les uniques** : un finding vu par une seule passe peut être le plus important (souvent la
   logique métier qu'aucun scanner ne voit). Il passe en priorité de **vérification manuelle**.

## Passer la main

Le lot dédoublonné part vers `secu-analyse-renforcee` (vérifier atteignabilité, coter) puis `dataviz-seki`
(restituer) — pour aboutir à un **rapport** de findings cotés **et une feuille de route** de correctifs
priorisés. Le volet données personnelles va vers `rgpd-data-mapping`.

## Garde-fous

- **Rien de sensible dans ce repo** : les sorties brutes des outils, les logs, les registres remplis sont des
  **résultats** → ils restent dans l'espace privé de l'équipe. Ici, uniquement la **méthode**.
- Une passe qui « ne retrouve plus » un point ne l'infirme pas : voir `GUIDELINES.md`, principe 4.
- Ne jamais faire exécuter à une IA un PoC destructif contre un système réel sans autorisation explicite.
