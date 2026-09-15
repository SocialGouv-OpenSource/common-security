#!/bin/sh
# =============================================================================
# link-skills.sh — (re)génère les symlinks .claude/skills/ -> vendor/<submodule>
# Déterministe et idempotent : à relancer après chaque bump de submodule.
# Les skills externes ne sont JAMAIS copiées : ce sont des liens vers les
# submodules épinglés sous vendor/. Voir SKILLS-EXTERNES.md.
#   Usage : sh vendor/link-skills.sh   (depuis la racine du dépôt)
# =============================================================================
set -eu

repo=$(git rev-parse --show-toplevel)
cd "$repo"
dst=".claude/skills"
made=0
collisions=0

# Purge des liens externes existants (on ne touche pas aux skills maison ni au
# lien dsfr-skill), pour repartir propre.
for l in "$dst"/*; do
  [ -L "$l" ] || continue
  target=$(readlink "$l")
  case "$target" in
    ../../vendor/*) rm -f "$l" ;;
  esac
done

link_one() { # $1 = chemin réel du dossier de skill (relatif à la racine)
  name=$(basename "$1")
  link="$dst/$name"
  if [ -e "$link" ] || [ -L "$link" ]; then
    printf '  ! collision, ignoré : %s (déjà présent)\n' "$name" >&2
    collisions=$((collisions + 1))
    return
  fi
  ln -s "../../$1" "$link"
  made=$((made + 1))
}

# 1) Cloudflare — 1 skill
[ -f vendor/cloudflare-security-audit/skills/security-audit/SKILL.md ] \
  && link_one vendor/cloudflare-security-audit/skills/security-audit

# 2) claude-red — toutes les skills offensive-* (Skills/<cat>/offensive-*/)
for d in vendor/claude-red/Skills/*/*/; do
  d=${d%/}
  [ -f "$d/SKILL.md" ] || continue
  link_one "$d"
done

printf '%s liens créés, %s collisions.\n' "$made" "$collisions"
[ "$collisions" -eq 0 ]
