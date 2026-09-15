# Skills externes — registre & convention de vendoring

Ce fichier est la **source de vérité** pour les skills qu'on aspire d'émetteurs tiers (sécurité et autres).
But : ajouter des émetteurs **un par un**, garder un **suivi de version propre**, et ne jamais mélanger leur
contenu avec nos skills maison.

> Règle : on **ne copie-colle jamais** une skill externe dans l'arbre. Chaque émetteur est un **submodule git
> épinglé** sous `vendor/`, et on **symlinke** les skills utilisées dans `.claude/skills/`. Le suivi de version
> = le pointeur de submodule (un bump = un commit visible). Voir la convention en bas.

## Registre des émetteurs ingérés

| Émetteur | `vendor/` | URL upstream | Commit épinglé | Licence | Skills exposées | Statut de relecture | Confiance |
|---|---|---|---|---|---|---|---|
| **Cloudflare** — security-audit | `cloudflare-security-audit` | github.com/cloudflare/security-audit-skill | `c1c8a8c` (2026-09-14) | MIT ✅ | `security-audit` (1) | **Complète** : 14 fichiers méthode + 2 scripts lus, aucun appel réseau (`fs`/`path`/`util`), aucune instruction cachée, `gitleaks` propre, tests `node --test` 65/65 | Haute |
| **claude-red** — offensive-* | `claude-red` | github.com/SnailSploit/Claude-Red | `24d7968` (2026-08-29, tag v0.3.0) | MIT ✅ (© SnailSploit / Kai Aizen) | 78 `offensive-*` (23 catégories) | **Partielle** : licence + structure + échantillon relus ; les 78 `SKILL.md` sont relus **à la demande**, à la famille, avant usage réel | Moyenne — voir réserves |
| **CyberMes** — framework dynamique | `cybermes` | github.com/Zyrexnn/Cybermes | `77dfeaf` (2026-09-12, v3.4.2-55) | Apache-2.0 ✅ | **Aucune** exposée dans `.claude/skills/` (outil, pas des skills Claude Code) | **Structure + licence** relues ; **skills/knowledge non relus** (407 `SKILL.md`, re-bundle d'autres collections) | Basse — usage outillé encadré |

**Réserves claude-red :** de nombreux repos **miroirs/forks identiques** existent (larsx2/claude-red, etc.) ; la
paternité première (SnailSploit) **n'est pas certifiée à 100 %**. On épingle donc un commit précis d'un upstream
choisi, et on relit chaque famille de skill avant de s'en servir sur une vraie cible. On **n'exécute pas**
`install.sh` / `convert_skills.py` / `tools/` du repo : on ne fait que **lire** `Skills/`.

**CyberMes — cas particulier (outil dynamique, pas des skills) :** framework semi-autonome (CLI « Hermes » +
serveur MCP) qui pilote de vrais outils (`nuclei`, `sqlmap`, `ffuf`, `httpx`, `katana`) contre une appli
**déployée**. On ne l'expose donc **pas** dans `.claude/skills/` : ses 407 `SKILL.md` **re-bundlent** d'autres
collections (hacktricks, PayloadsAllTheThings, Claude-BugHunter, strix…) et **entreraient en collision** avec
claude-red. Il reste sous `vendor/cybermes/` comme **outil** et **référence**. Usage :
- **exclusivement en Phase 2 bis** de `parcours-pentest` : cible **préprod** (URL contenant `staging`/`dev`/
  `preprod`, vérifiée par `guard-preprod.sh`), trafic marqué `User-Agent: social-pentester-dnum` whitelisté WAF ;
- **relire avant exécution** (Go/Node/Python + collections re-bundlées = surface de chaîne d'appro) ; ne pas
  lancer `entrypoint.sh`/Docker à l'aveugle ; les sorties (`output/`, `logs/`) restent privées ;
- coût de clone : le submodule embarque des images >1 Mo (hacktricks) — `--recurse-submodules` les tire.

**Non ingérés (volontairement) :**
- **Anthropic** (`anthropics/skills`) — référence + **spec** du format à suivre, mais les skills docx/pdf/pptx
  sont *source-available* (pas open source) : **on ne redistribue pas**. Pas de skill sécu.
- **Vercel** (`skills.sh`, `vercel-labs/skills`) — registre + CLI de **découverte** ; pas de skill sécu dédiée.
  On peut s'en servir pour *repérer*, jamais pour `npx skills add` en direct (chaîne d'appro non maîtrisée).

## Comment ça marche (cloner / mettre à jour)

```sh
# 1. Cloner AVEC les submodules (sinon vendor/ est vide et les liens cassent) :
git clone --recurse-submodules <url-du-repo>
#   ... ou après un clone simple :
git submodule update --init

# 2. Les symlinks .claude/skills/ sont versionnés : après un clone --recurse, ils résolvent déjà.
#    Les (re)générer seulement après un bump ou si l'upstream a ajouté/retiré des skills :
sh vendor/link-skills.sh
```

### Mettre à jour un émetteur (bump)

```sh
cd vendor/claude-red
git fetch && git checkout <nouveau-commit>   # relire le diff AVANT
cd ../..
sh vendor/link-skills.sh                       # resynchronise les liens
git add vendor/claude-red .claude/skills SKILLS-EXTERNES.md
git commit -m "bump claude-red -> <sha court>"  # 1 commit = 1 changement de version tracé
```

Puis mettre à jour la ligne « Commit épinglé » du registre ci-dessus.

### Ajouter un nouvel émetteur

```sh
git submodule add <url> vendor/<nom>
cd vendor/<nom> && git checkout <commit-relu> && cd ../..
sh vendor/link-skills.sh        # adapter le script si l'arbo des skills diffère
```

Puis : relire (méthode uniquement, pas d'appel réseau caché, pas d'instruction d'exfiltration), ajouter une
ligne au registre avec licence + statut de relecture + confiance. **La relecture humaine décide.**

## Place dans notre méthode (rappel des couches)

Les skills externes sont des **providers de technique** subordonnés à notre « constitution » :

- **Couche 0 (arbitre) :** `GUIDELINES.md` (cotation, atteignabilité) + `CLAUDE.md` (no-leak). Une skill
  externe ne redéfinit **jamais** nos critères.
- **Couche 1 (orchestration) :** `parcours-pentest` charge les providers **par leur nom** (pas au hasard de
  l'auto-activation) ; `audit-multi-ia` croise leurs sorties et pilote le multi-modèle + le budget.
- **Couche 2 (providers, ce registre) :** claude-red `offensive-*`, Cloudflare `security-audit`.
- **Couche 3 (restitution) :** `secu-analyse-renforcee`, `rgpd-data-mapping`, `dataviz-seki`.

Deux providers sur la même famille = **deux passes indépendantes** → on croise, le **code tranche**, dédup par
`fingerprint`. Le « 360° » se **mesure** par le coverage-ledger de `security-audit`, pas par le nombre de
modèles.

### Routage — quelle skill pour quoi

La table **famille de vuln → skill `offensive-*` → moteur recommandé** est dans `parcours-pentest` (§ Phase 2)
et `secu-analyse-renforcee` (§ Outillage). `security-audit` (Cloudflare) sert de **passe à couverture** dans
`audit-multi-ia`.

### Cotation : verdicts Cloudflare → notre grille (`GUIDELINES.md`)

| `security-audit` | Chez nous |
|---|---|
| `confirmed` · `critical` | **P1** · atteignable · `actuel` |
| `confirmed` · `high` | **P1** si pré-auth / données personnelles / secrets ; sinon **P2** |
| `confirmed` · `medium` | **P3** |
| `confirmed` · `low` / `informational` | **P4** |
| `needs_validation` (jamais de gravité) | **atteignable sous condition** — coter après levée du bloqueur |
| `rejected` | état **`infirmé`** (garder la trace) |
| notes `hardening` | **P4** durcissement |

Le `findings.json` produit par `security-audit` est **une passe** comme une autre dans `audit-multi-ia` :
on le normalise au format commun, puis on croise.

## Garde-fous

- **Où vont les résultats :** la sortie de `security-audit` (défaut `~/security-audit-skill/<repo>/`), les
  findings, rapports et PoC = **résultats** → espace d'audit privé de l'équipe, **jamais** dans ce dépôt.
- Le contenu de `vendor/` reste de la **méthode** (submodules publics). Aucune donnée ni finding réel n'y entre.
- Pas de test sur un système en ligne sans périmètre écrit et autorisation (voir `parcours-pentest`).
