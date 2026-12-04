# z.sh: a small zoxide for machines without it (plain bash + awk).
# Sourced from bashrc only when zoxide isn't installed.
#
#   z            go home
#   z foo        best-ranked visited folder matching foo
#   z foo bar    path contains foo, then bar (bar in the last folder name)
#   z -          previous folder
#   z <path>     an existing path: plain cd
#   zi [foo]     pick from a list (fzf if installed, else a numbered menu)
#
# Rank = visits, weighted by how recent the last one was (like zoxide:
# x4 within the hour, x2 within the day, /2 within the week, /4 older).
# Database: ~/.local/share/z/db, one "path|visits|last-visit" per line.

_Z_DB="${XDG_DATA_HOME:-$HOME/.local/share}/z/db"

# record $PWD; runs after every prompt, but only works when the folder changed
_z_add() {
  [ "$PWD" = "${_Z_LAST:-}" ] && return
  _Z_LAST="$PWD"
  [ "$PWD" = "$HOME" ] && return

  [ -f "$_Z_DB" ] || { mkdir -p "${_Z_DB%/*}" && : > "$_Z_DB"; } || return

  awk -F'|' -v dir="$PWD" -v now="$(date +%s)" '
    $1 == dir { $2 += 1; $3 = now; found = 1 }
    NF == 3 { rank[$1] = $2; seen[$1] = $3; total += $2 }
    END {
      if (!found) { rank[dir] = 1; seen[dir] = now; total += 1 }
      # keep the file small: past 5000 visits in total, everything ages
      # by 10% and folders that drop under 1 visit are forgotten
      for (d in rank) {
        r = rank[d]
        if (total > 5000) r *= 0.9
        if (r >= 1) printf "%s|%s|%s\n", d, r, seen[d]
      }
    }' OFS='|' "$_Z_DB" > "$_Z_DB.$$" && mv -f "$_Z_DB.$$" "$_Z_DB"
}

# matching folders, best first (case-insensitive, keywords in order)
_z_list() {
  [ -f "$_Z_DB" ] || return
  awk -F'|' -v kws="$*" -v now="$(date +%s)" '
    BEGIN { n = split(tolower(kws), kw, " ") }
    {
      path = tolower($1)
      pos = 1
      for (i = 1; i <= n; i++) {
        at = index(substr(path, pos), kw[i])
        if (!at) next
        pos += at + length(kw[i]) - 1
      }
      # the last keyword must be in the last folder name, as in zoxide
      if (n) {
        m = split(path, part, "/")
        if (!index(part[m], kw[n])) next
      }
      age = now - $3
      w = age < 3600 ? 4 : age < 86400 ? 2 : age < 604800 ? 0.5 : 0.25
      printf "%f|%s\n", $2 * w, $1
    }' "$_Z_DB" | sort -t'|' -k1,1 -rn | cut -d'|' -f2-
}

z() {
  if [ $# -eq 0 ]; then
    cd ~ || return
    return
  fi

  if [ "$1" = "-" ]; then
    cd - >/dev/null || return
    return
  fi

  if [ $# -eq 1 ] && [ -d "$1" ]; then
    cd "$1" || return
    return
  fi

  local d
  while IFS= read -r d; do
    if [ -d "$d" ] && [ "$d" != "$PWD" ]; then
      cd "$d" || return
      return
    fi
  done < <(_z_list "$@")

  echo "z: no match for '$*'" >&2
  return 1
}

zi() {
  local d dirs=()

  while IFS= read -r d; do
    [ -d "$d" ] && dirs+=("$d")
  done < <(_z_list "$@" | head -n 30)

  if [ ${#dirs[@]} -eq 0 ]; then
    echo "zi: no match${*:+ for '$*'}" >&2
    return 1
  fi

  if command -v fzf >/dev/null 2>&1; then
    d="$(printf '%s\n' "${dirs[@]}" | fzf --height 40% --reverse)" && cd "$d"
    return
  fi

  local PS3="z> "
  select d in "${dirs[@]}"; do
    [ -n "$d" ] && cd "$d"
    break
  done
}

# after the prompt function, so the prompt still sees the last command's status
case "$PROMPT_COMMAND" in
  *_z_add*) ;;
  *) PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }_z_add" ;;
esac
