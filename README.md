# common-security

**Méthodes de pentest multi-IA** pour nos repos — repo interne SocialGouv.

Objectif : documenter **comment mener un pentest de code assisté par plusieurs IA** (Codex, Claude, DeepSeek,
Seki…), chacune apportant une **vision différente** — puis suivre des guidelines communes et **trier / classer**
les résultats selon nos critères (gravité, atteignabilité, domaine, état).

**Vision cible (industrialisation).** À terme : « lâcher X IA sur un repo » pour le démolir, trouver les failles,
et produire automatiquement **un rapport + une feuille de route** de correctifs priorisés — reproductible sur
**tous nos projets**. Aujourd'hui c'est manuel (méthode « Seki ») ; ce repo capitalise la méthode pour l'outiller.

> ⛔ Ce repo partage la **méthode**, jamais les **résultats** : aucun finding réel, aucune donnée, aucun secret
> d'un repo audité. Voir `CLAUDE.md`. Les guardians `pre-commit`/`pre-push` l'imposent.

## Le parcours

Le playbook complet est la skill **`parcours-pentest`** : cadrage → recon → **tests précis par famille**
(avec la skill offensive à charger + le prompt pour orienter l'IA) → croisement multi-IA → triage → rapport +
feuille de route. Inspiré de la méthodo **claude-red** (skills par famille) et d'un harnais de scénarios précis.

En résumé, en 4 temps :

1. **Balancer les IA & outils** (`audit-multi-ia`) — plusieurs passes **indépendantes** : moteurs aux angles
   différents (**Claude, Codex, DeepSeek, Gemini, Seki**…) + scanners SAST/deps/secrets. Style & routage de
   chaque moteur : **`MOTEURS-IA.md`**.
2. **Suivre les guidelines** (`GUIDELINES.md`) — la grille commune : ce qu'on cherche, comment on vérifie.
3. **Trier & classer** (`secu-analyse-renforcee` + `GUIDELINES.md`) — vérifier (déclaré ≠ exécuté ≠ atteignable),
   dédoublonner, coter.
4. **Restituer** (`dataviz-seki` + `dsfr-docs`) — **rapport** coté **+ feuille de route** priorisée, HTML
   imprimable. *(Le rapport rempli reste dans l'espace privé de l'équipe, pas dans ce repo.)*

Volet spécifique **données personnelles** : `rgpd-data-mapping` (détecter & qualifier les DCP d'un repo).

## Skills

| Skill | Rôle |
|---|---|
| `demarrer` | Point d'entrée dev : cadre l'audit (cible, focus, profils, budget), réclame les infos manquantes (API…), rappelle la règle (analyse locale + dynamique préprod encadrée par UA whitelisté), oriente vers le parcours |
| `parcours-pentest` | Playbook complet : parcours phase par phase, tests précis, prompts pour orienter l'IA |
| `audit-multi-ia` | Orchestrer plusieurs IA/outils sur un repo, croiser et dédoublonner les sorties |
| `secu-analyse-renforcee` | Vérifier & trier les findings (atteignabilité, cotation) façon « Seki » |
| `rgpd-data-mapping` | Détecter & qualifier les données personnelles manipulées par un repo |
| `design-rapport` | Design moderne et lisible des livrables (hero, tuiles KPI, cartes de finding, cotation visuelle) en DSFR |
| `dataviz-seki` | Restituer un registre de risques en HTML imprimable |
| `dsfr-docs` | Gabarit de page HTML (DSFR) pour la restitution (optionnel) |

### Skills externes (vendorisées)

En plus des skills maison, on aspire des skills d'émetteurs tiers **sans copie** : chaque émetteur est un
**submodule git épinglé** sous `vendor/`, symlinké dans `.claude/skills/`. Aujourd'hui :

- **claude-red** (`SnailSploit`, MIT) — 78 skills `offensive-*` (une par famille de vuln : IDOR, JWT, SSRF,
  cloud, conteneurs, CI/CD…) pour orienter l'IA lors des tests.
- **security-audit** (Cloudflare, MIT) — audit statique source-first : registre de couverture, chasseurs
  isolés, vérification adversariale, `findings.json` validé.
- **CyberMes** (`Zyrexnn`, Apache-2.0) — framework **dynamique** (CLI/MCP) qui pilote `nuclei`/`sqlmap`/`ffuf`…
  Outil, pas des skills Claude Code (non exposé dans `.claude/skills/`). **Préprod uniquement**, via la Phase 2
  bis de `parcours-pentest` (URL `staging`/`dev`/`preprod` + `User-Agent: social-pentester-dnum` whitelisté WAF).

Le registre (URL, commit épinglé, licence, statut de relecture), la convention de vendoring et la procédure de
mise à jour sont dans **`SKILLS-EXTERNES.md`**. Cloner avec `git clone --recurse-submodules`.

Vue d'ensemble illustrée (tous les outils + couverture et pistes) : **`index.html`** (page DSFR autonome).

## Documents

| Doc | Rôle |
|---|---|
| `GUIDELINES.md` | Bonnes pratiques + critères de tri/classement (gravité, atteignabilité, domaine, état) |
| `MOTEURS-IA.md` | Style propre & nouveautés de chaque moteur IA + tableau de routage |

## Guardians (protection commit & push)

Le repo embarque des hooks qui **bloquent** tout contenu sensible (finding rempli, donnée, secret, clé, binaire
> 1 Mo, symlink hors dépôt), au `commit` **et** au `push`, avec `gitleaks` en renfort.

Activation (une fois par clone) :

```sh
git config core.hooksPath hooks
# optionnel : framework pre-commit (CI / autres postes)
pip install pre-commit && pre-commit install
```

## Contribuer

Une contribution = de la **méthode** (une skill, une guideline, un outil, un gabarit). Jamais un résultat
d'audit. Anonymiser tout exemple. Le guardian vérifie ; la relecture humaine décide.
