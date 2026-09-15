#!/bin/sh
# =============================================================================
# guard-preprod.sh — garde-fou de cible pour les tests DYNAMIQUES (Phase 2 bis)
# Refuse toute cible dont l'URL ne contient pas 'staging', 'dev' ou 'preprod'.
# À appeler AVANT tout outil dynamique (nuclei, sqlmap, ffuf…) ou dans le harnais
# privé. Ce n'est pas une garantie (un WAF whitelisté sur l'UA reste la vraie
# barrière), mais un premier verrou pour ne jamais viser la prod par erreur.
#   Usage : sh guard-preprod.sh https://staging.mon-appli.example
# =============================================================================
set -eu

url=${1:-}
[ -n "$url" ] || { echo "usage: $0 <url-cible-preprod>" >&2; exit 2; }

lc=$(printf '%s' "$url" | tr 'A-Z' 'a-z')
case "$lc" in
  *staging*|*preprod*|*dev*)
    echo "OK cible préprod : $url"
    echo "Rappel : tout le trafic DOIT porter  User-Agent: social-pentester-dnum"
    echo "         (whitelisté sur le WAF de préprod, jamais celui de prod)."
    exit 0 ;;
  *)
    echo "REFUS : '$url' ne contient pas staging|dev|preprod." >&2
    echo "        Test dynamique interdit hors préprod. Voir parcours-pentest Phase 2 bis." >&2
    exit 1 ;;
esac
