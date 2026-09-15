---
name: demarrer
description: Point d'entrée pour un dev qui veut auditer / pentester SON propre projet avec cette boîte à outils. Cadre l'intervention (cible, périmètre, profils d'attaquant, budget), réclame les infos manquantes (specs API, routes, schéma de données, config), rappelle la règle 100% local, puis oriente vers le parcours et les bonnes skills. Use when a developer asks where to start, how to audit their project, how to use this toolkit, or begins a security review here.
---

# Démarrer — accompagner un dev pour auditer son projet

Cette boîte à outils sert à **pentester ses propres applications** (autorisé, défensif). Ce fichier oriente le
dev : cadrer l'intervention, réclamer ce qui manque, puis lancer le bon parcours. On ne produit **jamais** de
résultat dans ce dépôt (voir `CLAUDE.md`).

## ⛔ Règle : analyse locale, et dynamique SEULEMENT sur préprod encadrée

- **Analyse (statique + IA) : 100% locale.** Elle se fait sur une **copie du code**, sur la machine du dev, au
  besoin en **bac à sable local** (réseau coupé) — c'est ce qu'impose déjà `security-audit`. **Rien ne sort** :
  pas de `WebFetch`/`WebSearch` sur le code de la cible, pas d'upload, pas de connecteur externe.
- **Tests dynamiques : préprod UNIQUEMENT.** La seule cible en ligne acceptable est une **préprod** maîtrisée
  (données fictives), **jamais la prod ni l'externe**. Tout le trafic porte l'en-tête
  **`User-Agent: social-pentester-dnum`**, whitelisté sur le **WAF de préprod** (pas celui de prod). Cadre
  complet : `parcours-pentest` **Phase 2 bis**.
- **Les résultats restent privés** (findings, rapports, PoC) → espace d'audit privé de l'équipe, **hors de ce
  dépôt**.
- Toujours : **périmètre + autorisation écrite** (`parcours-pentest` Phase 0), aucun PoC destructif, aucun test
  de charge sur une préprod partagée.

## Étape 1 — Vérifier l'installation (une fois)

```sh
# Cloner AVEC les submodules (sinon vendor/ est vide et les skills externes cassent) :
git clone --recurse-submodules git@github.com:SocialGouv/common-security.git
git config core.hooksPath hooks        # activer les guardians pre-commit / pre-push
node --version                         # requis par les validateurs de security-audit
sh vendor/link-skills.sh               # (au besoin) régénérer les symlinks des skills externes
```

Note : `dsfr-skill` / `dsfr-docs` sont spécifiques DomiFa (rendu DSFR) ; inutiles pour un projet générique. Le
cœur sécu (`offensive-*`, `security-audit`, `parcours-pentest`, `audit-multi-ia`, `secu-analyse-renforcee`,
`rgpd-data-mapping`) est portable sur n'importe quel repo.

## Étape 2 — Cadrer AVANT de lancer (poser ces questions au dev)

Ne pas démarrer un audit sans ces réponses. **Demander explicitement :**

1. **Cible.** Quel repo / chemin local ? Figer `repo@commit` (identique pour toutes les passes, pour comparer).
2. **Sur quoi se concentrer ?** Domaines prioritaires et zones sensibles : auth/authz, API, upload de fichiers,
   logique métier / paiement, endpoints admin, **données personnelles (RGPD)**, secrets/config, dépendances,
   CI/CD, infra/conteneurs. → oriente le choix des skills `offensive-*` et des compagnons `security-audit`.
3. **Profils d'attaquant.** Quels rôles existent (anonyme, utilisateur, gestionnaire, admin, super-admin) ? Un
   second tenant/organisation pour tester le cross-tenant ? C'est ce qui rend les tests IDOR/privesc réalistes.
4. **Budget & arrêt.** Plafond de tokens/agents, profil (`quick` d'abord), règle d'arrêt (voir `audit-multi-ia`
   § budget). On commence petit et scopé.
5. **Périmètre / out-of-scope.** Ce qu'on ne teste pas, et l'autorisation (même interne).

### Infos manquantes à réclamer au dev (souvent absentes du code seul)

Sans elles, une piste reste `needs_validation` / « atteignable sous condition » plutôt que confirmée :

- **API** : spec OpenAPI/Swagger, collection Postman, liste des routes réelles, versions d'API, endpoints non
  documentés.
- **Données** : schéma de la base, migrations, où sont les DCP (→ `rgpd-data-mapping`), jeux de données
  **fictifs** pour les tests locaux.
- **Auth** : mécanisme (session, JWT, OAuth…), comptes de test par rôle, second tenant.
- **Config / déploiement** : variables d'environnement et fichiers de config **sans secrets** (décrire le type
  et l'emplacement, jamais la valeur), reverse-proxy/WAF éventuel, `.env.example`.
- **Pour la Phase 2 bis (dynamique)** : y a-t-il une **préprod** disponible ? L'UA `social-pentester-dnum`
  est-il **whitelisté sur son WAF** ? Sinon, s'en tenir au statique local.
- **Dépendances** : lockfiles à jour (npm/pnpm/pip…), pour distinguer déclaré ≠ exécuté.
- **Doc d'archi** : entrées non maîtrisées, frontières de confiance, services annexes.

Si un élément manque, **le noter comme bloqueur** et proposer une vérification locale sûre — ne pas deviner le
comportement d'un déploiement absent du code.

## Étape 3 — Lancer le parcours (4 temps)

1. **Cadrage + recon** → skill **`parcours-pentest`** (Phases 0–1).
2. **Balancer les passes** → **`audit-multi-ia`** : plusieurs moteurs (voir `MOTEURS-IA.md`) + scanners
   déterministes (gitleaks, osv-scanner, semgrep… en local) + la passe à couverture **`security-audit`**
   (profil `quick`, `budget` fixé). Charger la bonne skill `offensive-*` par famille (table dans
   `parcours-pentest` Phase 2).
3. **Trier & coter** → **`secu-analyse-renforcee`** + **`GUIDELINES.md`** (déclaré≠exécuté≠atteignable, P1..P4).
   Volet données personnelles → **`rgpd-data-mapping`**.
4. **Restituer** → **`dataviz-seki`** (+ `dsfr-docs`) : rapport coté + feuille de route. **Livrable privé,
   hors dépôt.**

## Rappels

- Le « 360° » se **mesure** par le coverage-ledger de `security-audit` (ce qui a été couvert / pas couvert),
  pas par le nombre de modèles.
- Les skills externes sont vendorisées en submodules : provenance et cotation dans `SKILLS-EXTERNES.md`.
- En cas de doute sur la sensibilité d'un contenu : le considérer comme sensible, il ne sort pas.
