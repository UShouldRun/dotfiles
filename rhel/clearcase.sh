# clearcase: one git-like front for the ClearCase / cc* commands.
#   clearcase              the list below (same as `clearcase help`)
#   clearcase SUB [ARGS]   ARGS go on to the real command
# A function, not a script, so `view` and the rest run in this shell.
# Sourced from bashrc. ccd stays its own command (cd needs this shell).

# name | args | what it does   (the help and Tab completion read this)
_CC_CMDS='
#VIEW & SCOPE
view||list views and enter the one you pick
views|USER|show USER'\''s views
scope|ER TH / DNDM|set the buildscope on this view
rmview||remove a view
config||all data about your stream and baselines
fi||stream FI of the current view
chgfi|USER|transfer the FI here to USER
#CHECKOUT / CHECKIN
checkout|FILE...|check out
uncheckout|FILE...|undo checkout
checkin|FILE...|check in, no comment
lsco||your checkouts in this view, all VOBs
lscoall||every checkout, by everyone, sorted
checkinall||check in everything in lsco
uncheckoutall||undo every checkout in lsco, drop the changes
private||list view-private files
rmkeep||delete the .contrib / .keep files
#ACTIVITIES & DELIVERY
setact|ACTIVITY|set the activity for your view
act||current activity
acts||detailed list of activities
checkinact||check in everything in the current activity
uncheckoutact||undo every checkout in the activity, drop changes
deliver|[-o]|deliver (-o: skip the tests)
cwbd|[-c TEST|--delete-all]|check work before delivery
cwbdinfo|[-fl]|cwbd status (-fl: full output)
#BUILD
make|[clean|raw_debug|coverage|interfaces]|build (ccmake)
cleanbuild||full clean build (wololo)
builderr||show the ccmake errors
updscope|[-a]|set the xinc symlinks
fixinc||external files missing: rebuild xifs/xinc
bldenv|[-r]|ccupd_bldenv (-r: empty XIFS and DO vobs)
#STREAMS, BASELINES & MERGE
mkdumbo|-b BL NAME / -r PROJECT|make a dumbo from a baseline / project
rmdumbo||remove a dumbo stream (and its view)
rebase|[-l|-c|-a]|rebase (-a: abort)
rebasebuild||rebase, build, complete the rebase
mkbl||create a baseline in your stream
blbuilt||build, make a baseline, mark it BUILT
merge|-m -st stream:VIEW@/vobs/litho_projects1|merge (ccmerge)
changes||overview of the changes in your view
lschanges|[COMPONENT]|list the changes, only COMPONENT if given
patch|...|generate-patch
#REVIEW & MISC
review|ID|upload your view'\''s files to review ID
collab|addfiles ID FILE...|ccollab, e.g. add non-ClearCase files
passwd||update the ClearQuest password
'

_cc_help() {
  local b=$'\e[1m' g=$'\e[32m' c=$'\e[36m' y=$'\e[33m' d=$'\e[2m' r=$'\e[0m'
  local line name args desc

  printf '%sclearcase%s SUB [ARGS]   %s(ccd stays ccd)%s\n' "$b$g" "$r" "$d" "$r"

  while IFS= read -r line; do
    case "$line" in
      '') continue ;;
      '#'*) printf '\n%s%s%s\n' "$b$c" "${line#\#}" "$r"; continue ;;
    esac
    # name is the first field, desc the last; args (which may hold |) between
    name="${line%%|*}"
    desc="${line##*|}"
    args="${line#*|}"; args="${args%|*}"
    printf '  %s%-14s%s %-24s %s\n' "$y" "$name" "$r" "$args" "$desc"
  done <<<"$_CC_CMDS"
  printf '\n'
}

_cc_lsco() { cleartool lsco -avobs -cview -s; }

clearcase() {
  local sub="${1:-help}"
  [ $# -gt 0 ] && shift

  case "$sub" in
    help|-h|--help) _cc_help ;;

    view)          ccset_view "$@" ;;
    views)         ccset_view -lu "$@" ;;
    scope)         ccset_buildscope -a "$@" ;;
    rmview)        ccrm_view "$@" ;;
    config)        ccget_config "$@" ;;
    fi)            cs_get_fi "$@" ;;
    chgfi)
      [ -n "$1" ] || { echo "usage: clearcase chgfi USER" >&2; return 1; }
      ccchg_fi -n "$1" .
      ;;

    checkout)      cleartool co -nc "$@" ;;
    uncheckout)    cleartool unco "$@" ;;
    checkin)       cleartool ci -nc "$@" ;;
    lscheckout)     _cc_lsco ;;
    lsccheckoutall) cleartool lscheckout -all -fmt '%Tf\t%n\n' | sort ;;
    checkinall|uncheckoutall)
      local files
      mapfile -t files < <(_cc_lsco)
      if [ ${#files[@]} -eq 0 ]; then
        echo "nothing checked out"
      elif [ "$sub" = checkinall ]; then
        cleartool ci -nc "${files[@]}"
      else
        cleartool unco -rm "${files[@]}"
      fi
      ;;
    private)       ccget_privfiles "$@" ;;
    rmkeep)
      cleartool lsprivate \
        | grep -E '\.contrib$|\.contrib\.[0-9]+$|\.keep$|\.keep\.[0-9]+$' \
        | grep -v '@@' | xargs -r rm
      ;;

    setact)        cleartool setact "$@" ;;
    act)           cleartool lsact -cact "$@" ;;
    acts)          cleartool lsact -l "$@" ;;
    checkinact)    cleartool ci -nc -cact "$@" ;;
    uncheckoutact) cleartool unco -cact -rm "$@" ;;
    deliver)       ci_deliver "$@" ;;
    cwbd)          cwbd "$@" ;;
    cwbdinfo)      cwbd_adm info "$@" ;;

    make)          ccmake "$@" ;;
    cleanbuild)    ccupdate_scope -a -b && ccupd_bldenv -r -y && ccmake interfaces && ccmake ;;
    builderr)      cclst_builderr "$@" ;;
    updscope)      ccupdate_scope "$@" ;;
    fixinc)        ccupdate_scope -a && ccmake interfaces ;;
    bldenv)        ccupd_bldenv "$@" ;;

    mkdumbo)       ccmk_dumbo "$@" ;;
    rmdumbo)       ccrm_dumbo "$@" ;;
    rebase)        ccrebase "$@" ;;
    rebasebuild)   ccrebase -l && ccmake && ccrebase -c ;;
    mkbl)          ccmk_bl "$@" ;;
    blbuilt)       ccmake && ccmk_bl && ccset_bl_stat -r -P BUILT ;;
    merge)         ccmerge "$@" ;;
    changes)       ccget_changes "$@" ;;
    lschanges)
      if [ -n "$1" ]; then cclst_changes | grep -- "$1"; else cclst_changes; fi
      ;;
    patch)         generate-patch "$@" ;;

    review)        ccollab_upload -r "$@" ;;
    collab)        ccollab "$@" ;;
    passwd)        cqset_passwd "$@" ;;

    *)
      echo "clearcase: unknown command '$sub' (clearcase help)" >&2
      return 1
      ;;
  esac
}

# Tab completes the subcommand, then file names
_clearcase_complete() {
  if [ "$COMP_CWORD" -eq 1 ]; then
    local names
    names="help $(sed -n '/^[^#]/s/|.*//p' <<<"$_CC_CMDS")"
    mapfile -t COMPREPLY < <(compgen -W "$names" -- "${COMP_WORDS[1]}")
  else
    mapfile -t COMPREPLY < <(compgen -f -- "${COMP_WORDS[COMP_CWORD]}")
  fi
}
complete -o filenames -F _clearcase_complete clearcase
