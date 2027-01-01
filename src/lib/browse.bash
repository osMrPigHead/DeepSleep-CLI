# part: lib/browse — one level at a time, so a picker shows names instead of paths.
#
# Lines handed to fzf are `label<TAB>absolute path`. fzf displays and matches only
# the first column (--with-nth=1); the preview and our own dispatch read the hidden
# second column through {+2}, which fzf expands shell-quoted. Do not use {q} here —
# that is fzf's query string, not a quoted path.

__DSLP_UP='../  up one level'
__DSLP_USE_DIR='[ok]  use this directory'
__DSLP_NEW_DIR='[+]  new directory here'

__dslp_viewer_cmd() {
    if command -v batcat >/dev/null 2>&1; then
        printf '%s' 'batcat --paging=never --color=always --style=numbers'
    elif command -v bat >/dev/null 2>&1; then
        printf '%s' 'bat --paging=never --color=always --style=numbers'
    else
        printf '%s' 'cat'
    fi
}

__dslp_parent() {
    local dir=${1%/}
    dir=${dir%/*}

    printf '%s' "${dir:-/}"
}

# Both directory actions are confined to archive/<category>/ and its descendants, so
# files never land straight in archive/ and no one drops a stray folder there: the
# layout stays exactly three categories deep. inbox/ is the exception: it is a scratch
# store whose folders `dslp add` has to be able to pick.
__dslp_in_category() {
    local dir=$1 category

    for category in contests practice templates; do
        case $dir in
            "$DSLP_HOME/archive/$category" | "$DSLP_HOME/archive/$category"/*)
                return 0
                ;;
        esac
    done

    return 1
}

__dslp_actionable_dir() {
    local dir=$1

    case $dir in
        "$DSLP_HOME/inbox" | "$DSLP_HOME/inbox"/*)
            return 0
            ;;
    esac

    __dslp_in_category "$dir"
}

# Emits label<TAB>path for one level. mode=file lists folders and files, mode=dir
# lists folders only plus the two directory actions. Dotfiles are skipped: they are
# editor droppings, not problems. An optional prefer names one file to pin to the
# first line, because fzf parks its cursor on whatever comes first.
__dslp_entries() {
    local mode=$1 dir=$2 root=$3 prefer=${4:-}
    local -a dirs=() files=()
    local entry

    if [ "$mode" = file ] && [ -n "$prefer" ] && [ -f "$dir/$prefer" ]; then
        printf '%s\t%s\n' "$prefer" "$dir/$prefer"
    fi

    for entry in "$dir"/*; do
        [ -e "$entry" ] || continue
        if [ -d "$entry" ]; then
            dirs+=("$entry")
        elif [ "$mode" = file ]; then
            files+=("$entry")
        fi
    done

    if [ "$mode" = dir ] && __dslp_actionable_dir "$dir"; then
        printf '%s\t%s\n' "$__DSLP_USE_DIR" "$dir"
        printf '%s\t%s\n' "$__DSLP_NEW_DIR" "$dir"
    fi
    if [ "$dir" != "$root" ]; then
        printf '%s\t%s\n' "$__DSLP_UP" "$(__dslp_parent "$dir")"
    fi

    if [ "${#dirs[@]}" -gt 0 ]; then
        while IFS= read -r entry; do
            [ -n "$entry" ] || continue
            printf '%s/\t%s\n' "${entry##*/}" "$entry"
        done < <(printf '%s\n' "${dirs[@]}" | LC_ALL=C sort -V)
    fi
    if [ "${#files[@]}" -gt 0 ]; then
        while IFS= read -r entry; do
            [ -n "$entry" ] || continue
            [ "${entry##*/}" = "$prefer" ] && continue
            printf '%s\t%s\n' "${entry##*/}" "$entry"
        done < <(printf '%s\n' "${files[@]}" | LC_ALL=C sort -V)
    fi
}

# __dslp_browse <file|dir> <start-dir> <prompt> [prefer-file]
# Prints the chosen absolute path; returns 1 when the user aborts.
__dslp_browse() {
    local mode=$1 start=$2 prompt=$3 prefer=${4:-}
    local cur=$start viewer preview header picked label path name

    viewer=$(__dslp_viewer_cmd)
    preview='if [ -d {+2} ]; then ls -1F -- {+2} | head -n 200; else '$viewer' -- {+2} </dev/null 2>/dev/null | head -n 200; fi'

    while :; do
        header="in ${cur#"$DSLP_HOME"/}
enter a folder to browse it, .. goes back"

        picked=$(__dslp_entries "$mode" "$cur" "$start" "$prefer" |
            __dslp_pick "$prompt" --delimiter=$'\t' --with-nth=1 \
                --header="$header" --header-first --preview="$preview" --ansi) || return 1

        label=${picked%%$'\t'*}
        path=${picked#*$'\t'}

        case $label in
            '')
                # fzf cannot yield this, but an empty pick must never be taken as a
                # path either.
                return 1
                ;;
            "$__DSLP_UP")
                cur=$path
                ;;
            "$__DSLP_USE_DIR")
                printf '%s' "$path"
                return 0
                ;;
            "$__DSLP_NEW_DIR")
                if ! __dslp_read_line 'new directory name: ' name; then
                    return 1
                fi
                if [ -z "$name" ]; then
                    continue
                fi
                name=$(__dslp_check_dirname "$name") || continue
                if ! mkdir -p -- "$cur/$name"; then
                    __dslp_err "cannot create $cur/$name"
                    continue
                fi
                cur="$cur/$name"
                ;;
            */)
                cur=$path
                ;;
            *)
                printf '%s' "$path"
                return 0
                ;;
        esac
    done
}
