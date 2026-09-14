---
name: rgpd-data-mapping
description: Détecter et qualifier les données à caractère personnel (DCP) manipulées par un repo, à partir du code (modèle de données, migrations, anonymiseur, DTO, exports) plutôt que de suppositions — pour alimenter un registre des traitements, une AIPD/DPIA, une revue de minimisation ou de durées de conservation. Use when an audit must cover personal data: mapping fields, categorizing them, flagging sensitive/free-text data, checking retention and data flows. Alimente ensuite le tri (secu-analyse-renforcee) et la restitution (dataviz-seki).
---

# Cartographier & qualifier les données personnelles d'un repo (RGPD)

But : produire un inventaire **fiable** des DCP qu'un repo traite, en lisant le **code**, jamais de mémoire, et
en citant `fichier:ligne`. Sert de base à un registre des traitements, une AIPD, une revue de minimisation.

## Où lire la vérité (par ordre de fiabilité)

| Source | Ce qu'on y lit |
|---|---|
| **Anonymiseur** (si le repo en a un) | La liste **officielle** des champs personnels : tout ce qui est transformé pour une base de test **est** une DCP, et le traitement montre la sensibilité. *Ex. DomiFa : `.anonymizer/ts-transformers/*.ts` + doc `docs/audits/anonymisation-colonnes.md`.* |
| **Modèle de données** | Colonnes réelles, types, relations, nullabilité (entités ORM / schéma SQL / migrations). |
| **DTO / validation / (dé)sérialisation** | Ce qui entre et sort par l'API — champs exposés. |
| **Exports & rapports** | Colonnes réellement diffusées (Excel/CSV/PDF) — souvent le vrai périmètre de fuite. |
| **Logs & traces** | DCP « de connexion » : IP, identifiants, sessions ; risque de PII loggée par erreur. |
| **Intégrations sortantes** | SMS/email/paiement/open-data : DCP qui quittent le système. |

Règle de qualification : **un champ anonymisé = une DCP**. Un champ *conservé* par l'anonymiseur (statut, énum,
compteur, date de gestion) n'en est en principe pas une — le vérifier.

## Repérer les DCP quand il n'y a pas d'anonymiseur

- Motifs de noms de colonnes/champs : `nom|prenom|surname|email|mail|phone|tel|adresse|address|birth|naissance|
  ip|iban|nir|ssn|passport|dob|geoloc|lat|lng|token|session`.
- **Toute zone de texte libre** (notes, commentaires, entretien, support) = **risque de données sensibles
  art. 9** par nature (santé, situation sociale, origine…).
- Fichiers joints / uploads = DCP potentielles (pièces d'identité, justificatifs).
- Identifiants techniques dérivés d'une DCP (clé de recherche « nom+prénom ») = DCP.

## Qualifier chaque champ (axes à renseigner)

1. **Catégorie** : identifiant direct / date de naissance / coordonnées / connexion (IP, login, session) /
   **sensible art. 9** / financière / biométrique.
2. **Personne concernée** : usager/client, tiers (ayant droit, souvent mineur), agent/salarié.
3. **Finalité & base légale** : à lire, pas à supposer (mission d'intérêt public, contrat, obligation légale,
   consentement). Citer la source.
4. **Durée de conservation** : chercher purge/archivage/anonymisation dans le code (jobs, services, migrations) ;
   citer `fichier:ligne`. Ne pas inventer un délai.
5. **Sensibilité (échelle interne)** : critique (art. 9 / public vulnérable) → élevée (identifiants) → modérée
   (connexion) → faible (énum/compteur). Sert de code couleur à `dataviz-seki`.
6. **Flux / destinataires** : où la donnée va (export, sous-traitant, portail, open-data). Vérifier que
   l'open-data **n'expose aucune** DCP.

## Méthode

1. Cadrer le périmètre (une table ? un domaine ? tout le repo ?).
2. Lister les champs réels (entité / schéma / DTO).
3. Croiser avec l'anonymiseur si présent → statut DCP + technique.
4. Compléter finalité / durée / base légale par lecture du code (citer).
5. Marquer les **zones de texte libre** et **uploads** comme risque art. 9.
6. Produire l'inventaire ; le rendre via `dataviz-seki` (sensibilité → couleur) si besoin.

## Garde-fous

- **Aucune vraie donnée dans ce repo** : l'inventaire décrit des **schémas** (noms de champs, catégories), jamais
  des valeurs. L'inventaire rempli d'un repo réel est un **résultat** → espace privé de l'équipe.
- Ne pas confondre énum conservée (statut) et DCP (la décision motivée en texte libre en est une).
- Les tiers (ayants droit, contacts) sont des DCP même sans compte. Logs/IP aussi.
- Résultat destiné à `secu-analyse-renforcee` (DCP exposée = gravité relevée) et `dataviz-seki`.
