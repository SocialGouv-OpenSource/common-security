# common-security — méthode & outils d'audit de code assisté par IA

Repo **interne SocialGouv**. Objectif : partager, entre nos équipes, **comment auditer un repo** — bonnes
pratiques, outils, leviers — en particulier **« balancer plusieurs IA » sur un dépôt**, suivre des guidelines,
puis **trier et classer** les résultats selon nos critères. Le contenu est **générique** : réutilisable sur
n'importe lequel de nos repos. DomiFa / les rapports « Seki » servent d'**exemples**.

## ⛔ Ce que ce repo partage — et ce qu'il ne contient JAMAIS

Ce repo diffuse la **méthode et l'outillage**. Il ne contient **jamais** :

- de **résultats d'audit / findings** réels (registre de risques rempli, rapport nominatif d'un repo audité) ;
- de **données** issues d'un repo audité (dumps, exports `.xlsx`/`.csv`, logs, captures, PII) ;
- de **secrets** (clés, tokens, `.env`, identifiants), ni d'**exploit prêt à l'emploi** ciblant un système réel.

Ces éléments restent dans l'**espace d'audit privé** de chaque équipe, hors de ce repo. Le hook `pre-commit`
(et `pre-push`) **bloque** ces contenus ; ce n'est pas un substitut à la relecture humaine avant de pousser.

> Règle simple : **si c'est de la méthode, ça peut entrer ; si c'est un résultat ou une donnée, non.**

## Contenu

```
common-security/
  README.md                 mission + mode d'emploi
  CLAUDE.md                 ce fichier
  GUIDELINES.md             bonnes pratiques d'audit + critères de tri/classement
  MOTEURS-IA.md             style & nouveautés de chaque moteur IA + routage
  SKILLS-EXTERNES.md        registre des émetteurs vendorisés + convention (submodules, MAJ, cotation)
  .claude/skills/
    demarrer/                point d'entrée dev : cadrage (focus, infos manquantes API…), règle analyse-locale /
                             dynamique-préprod (UA social-pentester-dnum whitelisté WAF), aiguillage
    parcours-pentest/        playbook complet : phases, tests précis, prompts pour orienter l'IA
    audit-multi-ia/          orchestrer plusieurs IA/outils sur un repo, croiser, dédoublonner
    secu-analyse-renforcee/  vérifier & trier les findings (déclaré≠exécuté≠atteignable), coter
    rgpd-data-mapping/       détecter & qualifier les données personnelles d'un repo
    design-rapport/          design moderne des livrables (hero, tuiles KPI, cartes, cotation visuelle) en DSFR
    dataviz-seki/            restituer un registre de risques (HTML imprimable)
    dsfr-docs/               gabarit de page HTML (DSFR, optionnel)
    offensive-*, security-audit -> symlinks vers vendor/ (skills externes ; voir SKILLS-EXTERNES.md)
  vendor/                   submodules git épinglés (émetteurs externes, méthode uniquement) :
    claude-red/              SnailSploit — 78 skills offensive-* (MIT)
    cloudflare-security-audit/  Cloudflare — skill d'audit source-first (MIT)
    cybermes/                Zyrexnn — framework dynamique (Apache-2.0) ; OUTIL, non exposé en skills ; préprod+UA
    link-skills.sh           (re)génère les symlinks .claude/skills/ -> vendor/ après un bump
  guard-preprod.sh          garde-fou : refuse une cible dynamique dont l'URL n'a pas staging|dev|preprod
  index.html                vue d'ensemble DSFR : tous les outils, la couverture et les pistes
  hooks/                    guardians pre-commit / pre-push
```

**Skills externes = submodules, jamais de copie.** On n'édite pas `vendor/` (sinon la MAJ devient un merge) ;
on épingle un commit, on relit, on symlinke. Tout le suivi (URL, commit, licence, relecture) est dans
`SKILLS-EXTERNES.md`. Cloner avec `git clone --recurse-submodules` (ou `git submodule update --init`).

## Conventions

- **Langue** : français. Vocabulaire neutre (repo, findings, atteignabilité, cotation).
- **Exemples** : on peut illustrer avec DomiFa/Seki, mais **jamais** avec une vraie donnée ou un vrai finding —
  toujours anonymiser / inventer.
- **Traçabilité** : une méthode qui dit « vérifier dans le code » exige de citer `fichier:ligne` du repo *audité*
  (dans les livrables privés, pas ici).
- **Skills** : un `SKILL.md` = une méthode réutilisable, pas un rapport. Actives quand on travaille dans ce repo.
