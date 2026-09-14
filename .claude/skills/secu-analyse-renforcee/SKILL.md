---
name: secu-analyse-renforcee
description: Vérifier et trier les findings d'un audit de code façon « Seki » — distinguer le déclaré de l'exécuté, prouver (ou infirmer) l'atteignabilité, coter la gravité selon nos critères, dédoublonner, et livrer un constat traçable et actionnable. Use when triaging AI/scanner findings, validating a CVE or a fix, prioritizing a backlog of vulnerabilities, or turning raw audit output into a defensible risk register. S'appuie sur audit-multi-ia (en amont) et GUIDELINES.md (critères).
---

# Analyse de sécurité renforcée : vérifier & trier les findings

But : transformer des findings bruts (issus de `audit-multi-ia`) en constats **vérifiés dans le code**, **cotés**
et **actionnables** — pas une liste de scanner recopiée. Toute affirmation se lit dans le code du repo audité et
se cite (`fichier:ligne`). Les critères de cotation et de tri sont dans `GUIDELINES.md`.

Exemple de référence (illustration, pas de donnée réelle) : les rapports « Seki » sur DomiFa — un constat = une
section « Ce qui est vérifié / Ce que ça expose / Le correctif », et un registre HTML (voir `dataviz-seki`).

## Le geste central : déclaré ≠ exécuté ≠ atteignable

Trois erreurs de scanner à corriger systématiquement (détail dans `GUIDELINES.md`, principes 1–3) :

1. **Déclaré ≠ exécuté.** Un bump de version dans le manifeste ne prouve rien. Vérifier le **lockfile** et le
   **point d'appel réel**.
   *Ex. réel constaté : une lib bumpée dans `package.json` mais dont le parseur effectivement chargé restait sur
   l'ancienne version, révélé par deux entrées dans le lockfile.* Preuve = résolution **unique** dans le lockfile.
2. **Vulnérable ≠ atteignable.** Tracer le flux jusqu'à une entrée non maîtrisée. Si le chemin vulnérable n'est
   pas emprunté → **exception documentée**, pas critique.
   *Ex. réel : un CVE déclenché à la lecture d'un fichier, alors que le repo n'utilisait cette lib que pour
   écrire → non atteignable.*
3. **Trouvé ≠ grave.** Coter par déclencheur (pré-auth ? authentifié ? interne ?) et impact réel, jamais par
   CVSS brut.

## Méthode (par finding)

1. **Reformuler** en une phrase : quoi, où, quel déclencheur.
2. **Localiser** dans le code : ouvrir le fichier, noter `fichier:ligne`.
3. **Déclaré/exécuté** : vérifier lockfile + point d'appel.
4. **Atteignabilité** : remonter le flux depuis une entrée non maîtrisée ; sinon → exception.
5. **Croiser les impacts transverses** : le finding expose-t-il des **données personnelles** ? (skill
   `rgpd-data-mapping`) → relève la gravité. Des **secrets** ? → P1 par défaut.
6. **Coter** : P1…P4 + atteignabilité + domaine + état (voir `GUIDELINES.md`).
7. **Correctif** : donner la commande/patch **et** la preuve qu'il atteint le code exécuté.
8. **Dédoublonner / dater** : comparer aux constats déjà émis ; un constat vérifié à la main reste vrai.

## Outillage technique (le « comment exploiter/vérifier »)

Ne pas réinventer les techniques : mobiliser des **skills offensives spécialisées** selon le domaine (hub
interne, p. ex. les ~59 skills `offensive-*` de l'atelier sécurité de l'équipe). Correspondances usuelles :

| Domaine du finding | Familles de skills à mobiliser |
|---|---|
| API / auth / logique | `offensive-api-security`, `offensive-business-logic`, `offensive-idor`, `offensive-jwt`, `offensive-oauth`, `offensive-race-condition` |
| Entrées web | `offensive-file-upload`, `offensive-xss`, `offensive-sqli`, `offensive-ssrf`, `offensive-ssti`, `offensive-xxe`, `offensive-open-redirect` |
| Dépendances / chaîne / CI | `offensive-supply-chain`, `offensive-dependency-confusion`, `offensive-deserialization`, `offensive-cicd-pipeline`, `offensive-cicd-secrets` |
| Infra / conteneurs / cloud | `offensive-cloud`, `offensive-container-escape`, `offensive-k8s-attacks` |
| Rédaction / post-incident | `offensive-reporting`, `forensic-intrusion-analysis` |

## Rendu

- **Rapport** : en-tête (date, cible = repo@commit, destinataires), un constat = une section
  (« vérifié / expose / correctif »). **Confidentiel**, reste dans l'espace privé de l'équipe.
- **Feuille de route** : les correctifs triés en séquence actionnable — P1 d'abord, effort estimé, dépendances
  entre correctifs, « quick wins » isolés. C'est le livrable qui rend l'audit exploitable par l'équipe.
- Registre visuel : voir `dataviz-seki` + `dsfr-docs`.
- Chaque chiffre/constat traçable à `fichier:ligne`.

## Garde-fous

- **Rien de sensible dans ce repo** : constats remplis, extraits de code vulnérable, PoC, secrets = résultats →
  hors de common-security. Ici, la méthode uniquement.
- Ne jamais coter au CVSS seul. Une passe qui ne retrouve pas un point ne l'infirme pas.
