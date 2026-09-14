# Moteurs IA pour le pentest — style propre & routage

Chaque moteur a **sa vision** : on ne les fait pas se répéter, on les fait se **compléter** (voir
`audit-multi-ia`). Ce document résume, pour le pentest de code, le **style durable** de chacun, ses
**nouveautés** (datées — elles vieillissent vite, revérifier), et **quel moteur pour quelle tâche**.

> ⚠️ Les versions ci-dessous sont à jour de **septembre 2026**. Les numéros de version bougent tous les mois :
> se fier au **style** (colonne durable), et revérifier les modèles avant une campagne.

## Panorama (septembre 2026)

### Claude (Anthropic) — le méthodique, sûr, qui rédige
- **Dernier** : **Claude Opus 5** (24/07/2026) — 1M tokens, *thinking* par défaut, molette d'effort à 5 niveaux ;
  Sonnet 5 en workhorse. Gains en agentic coding et computer use.
- **Force pentest** : raisonnement long → **atteignabilité, chaînage, logique métier** ; **robustesse à
  l'injection de prompt** en forte hausse (Gray Swan 5,5 %→2,0 % ; navigateur 31,5 %→3,7 %, 0 % en auto) — donc
  fiable pour piloter des agents/outils sans se faire détourner ; excellent pour **rédiger le rapport + la
  feuille de route** avec traçabilité `fichier:ligne`.
- **Style** : prudent, explique, trace, va rarement au-delà de la consigne.

### OpenAI / Codex — l'exécutant qui transforme le code à grande échelle
- **Dernier** : **GPT-5.2-Codex** (coding le plus avancé, **cyber renforcé**, SWE-Bench Pro 56,4 %,
  Terminal-Bench 2.0 64 %, long-horizon via *context compaction*, refactors/migrations à grande échelle) ;
  famille **GPT-5.6** (Sol/Terra/Luna), Sol flagship cyber.
- **Force pentest** : **générer et exécuter des PoC**, dérouler des transformations de code (appliquer un
  correctif de masse), tenir des tâches longues.
- **Style** : agressif/exécutant — ⚠️ tendance documentée à **aller au-delà de l'intention** (GPT-5.6 > 5.5) :
  à **cadrer strictement** (périmètre, pas d'action destructive).

### DeepSeek — le ratisseur économique, open-weight
- **Dernier** : **DeepSeek V4 Pro** (24/04/2026) — MoE 1,6 T (49 B actifs), **1M contexte**, optimisé
  **coding & long-contexte** ; **V4 Flash** (léger). Open-weight. (R2 = rumeur, non sorti.)
- **Force pentest** : **balayer un monorepo entier en une passe** à faible coût ; open-weight →
  **déployable en interne** (souveraineté / confidentialité des repos audités).
- **Style** : large et bon marché — idéal en **première passe de ratissage** avant les moteurs plus fins.

### Google / Gemini — le chasseur de vulnérabilités + patch auto
- **Dernier** : **Gemini 3.8 Flash** + **3.8 Flash Cyber** (09/2026) — modèle cyber : **détection de vulns +
  patching automatique** (CyberGym 86,2 % Pass@1, >70 % de découverte réelle sur 20 langages), accès défenseurs
  via *Fairwind* ; agent **CodeMender** (trouve + corrige) ; *Managed Agents* en sandbox.
- **Force pentest** : **découverte de vulnérabilités multi-langages** style « scanner IA » + **proposition de
  correctif** automatisée.
- **Style** : détection/patch industrialisé — bon comme **source indépendante** dans le croisement.

## Seki — le pipeline maison (référence de méthode)
« Seki » désigne notre **enchaînement multi-passes** (plusieurs IA + scanners, croisement, cotation, rapport).
Ce n'est pas un moteur mais **la méthode** que ce repo capitalise (voir `parcours-pentest`, `secu-analyse-renforcee`).

## Routage — quel moteur pour quoi

| Tâche du parcours | Moteur le plus adapté | Pourquoi |
|---|---|---|
| Ratissage initial d'un gros repo | **DeepSeek V4** (1M, low-cost, interne) | Volume + coût + confidentialité |
| Découverte de vulns multi-langages | **Gemini 3.8 Flash Cyber** | Spécialisé vuln discovery + patch |
| Logique métier / atteignabilité / chaînage | **Claude Opus 5** | Raisonnement long, prudent, trace |
| Générer/exécuter un PoC, refactor de masse | **Codex (GPT-5.2)** | Exécution, long-horizon (à cadrer) |
| Piloter des agents/outils sans détournement | **Claude Opus 5** | Robustesse prompt-injection |
| Rédaction rapport + feuille de route | **Claude Opus 5** | Structure, traçabilité |
| Vérification croisée d'un finding | **un moteur ≠ de celui qui l'a trouvé** | Indépendance = confiance |

**Règle d'or** : pour un finding à fort enjeu, exiger **≥ 2 moteurs indépendants** ; un désaccord se tranche
dans le **code** (déclaré ≠ exécuté ≠ atteignable), pas au vote.

## Coût & budget

Les moteurs n'ont pas le même coût : router en conséquence pour **moduler le crédit**.

| Rôle budgétaire | Moteurs typiques | Usage |
|---|---|---|
| **Bon marché / gros volume** | DeepSeek V4 (open-weight, déployable en interne), tiers Flash / Haiku | Ratissage large, première passe, échantillonnage |
| **Cher / forte valeur** | Claude Opus 5, Codex GPT-5.2 / Sol | Logique métier, vérification croisée, PoC, rédaction |

On ratisse avec le bon marché, on **réserve le cher aux candidats à fort enjeu**, et on **s'arrête au plafond**
ou quand le rendement tombe à zéro. Détail des leviers et des conditions d'arrêt : `audit-multi-ia` § « Maîtriser
le budget ».

## Sources (à revérifier — septembre 2026)
- Claude Opus 5 : anthropic.com (system card 24/07/2026), NeuralTrust, MarkTechPost.
- GPT-5.2-Codex / GPT-5.6 : openai.com, VentureBeat, Help Net Security, The Hacker News.
- DeepSeek V4 : sitepoint.com, introl.com, teamai.com.
- Gemini 3.8 (Flash / Flash Cyber) : blog.google, karmactive.com.
