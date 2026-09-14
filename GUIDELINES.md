# Guidelines d'audit de code

Grille commune pour auditer un repo et **classer** les findings de façon homogène d'une équipe à l'autre.
Elle s'applique quel que soit le repo et quelle que soit la source du finding (IA ou scanner).

## Principes (non négociables)

1. **Déclaré ≠ exécuté.** Un correctif dans `package.json`/`requirements`/manifeste ne prouve rien : vérifier
   le **lockfile** et le **code qui appelle réellement** la dépendance. Preuve = résolution unique dans le
   lockfile, pas la version déclarée.
2. **Vulnérable ≠ atteignable.** Chercher si le chemin vulnérable est **réellement emprunté** depuis une entrée
   non maîtrisée. Un CVE sur un chemin mort se **classe en « non atteignable »**, pas en critique.
3. **Trouvé ≠ grave.** La gravité dépend du **déclencheur** (pré-auth ? utilisateur authentifié ? interne ?) et
   de l'**impact réel** sur ce système, pas du score CVSS brut.
4. **Vérifié à la main > vu par un outil.** Un point confirmé par lecture du code reste vrai même si une passe
   ultérieure ne le retrouve pas. Toujours citer `fichier:ligne`.
5. **Croiser les sources.** Un finding confirmé par plusieurs IA/outils **indépendants** est plus fiable qu'un
   finding unique (voir skill `audit-multi-ia`).

## Critères de classement

Chaque finding porte **cinq** attributs. C'est ce qui permet de trier et de filtrer un registre.

### 1. Gravité / priorité

| Niveau | Définition (déclencheur + impact) | Délai attendu |
|---|---|---|
| **P1 — Critique** | Exploitable sans (ou avec faible) prérequis, impact majeur : RCE, fuite de données, prise de compte à grande échelle. | Immédiat |
| **P2 — Élevé** | Prérequis réaliste rempli → accès à des données ou compromission ; ou déni de service déclenchable. | Rapide |
| **P3 — Modéré** | Scénario restreint (accès interne, poste partagé, un compte donné) ou impact limité. | À planifier |
| **P4 — Faible / info** | Bonne pratique, durcissement, bruit de scanner justifié. | Backlog |

### 2. Atteignabilité
`atteignable` · `atteignable sous condition` · **`non atteignable (exception documentée)`**. Une exception se
justifie par un motif vérifié (chemin mort, entrée maîtrisée) et se consigne pour faire taire durablement le
scanner.

### 3. Domaine
`dépendances` · `secrets` · `authz/authn` · `injection` (SQLi/XSS/SSRF/SSTI/XXE…) · `logique métier` ·
`upload/fichiers` · `désérialisation` · `CI/CD` · `infra/conteneurs/cloud` · `données personnelles (RGPD)` ·
`crypto` · `configuration`.

### 4. État
`actuel` · `partiel` (correctif incomplet, cf. « déclaré ≠ exécuté ») · `corrigé` · `infirmé` · `accepté`.

### 5. Source
Quelle(s) passe(s) l'ont signalé : IA A / IA B / scanner deps / scanner secrets / revue humaine. Noter si
**croisé** (plusieurs sources) — augmente la confiance.

## Règles de tri (dans cet ordre)

1. **Dédoublonner** : un même défaut signalé par plusieurs sources = **un** finding (sources cumulées).
2. **Écarter le non-atteignable** vers les exceptions documentées (ne pas le laisser « rouge » indéfiniment).
3. **Coter** par gravité réelle (déclencheur + impact), pas par CVSS.
4. **Prioriser** P1 puis P2 ; croiser avec le domaine sensible (données personnelles, secrets, auth).
5. **Prouver le correctif** : indiquer la commande/patch **et** la preuve qu'il atteint le code exécuté.

## Ce qu'on ne met pas dans le registre partagé

Les valeurs sensibles (secret réel, extrait de données, PoC exploitable). On décrit le **type** et
l'**emplacement** (`fichier:ligne`), jamais la valeur. Le registre rempli reste dans l'espace privé de l'équipe.
