# part: cmd/contest — scaffold a whole round: a fresh archive/contests/<name>/ with
# one default file per problem, and the slots pointed straight at them.
#
# The name list is an fzf loop, not a one-shot picker: it starts as A..(Nth letter)
# and every pick renames that entry, until the user picks the trailing confirm item.
__dslp_cmd_contest() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp contest <problem-count>'
        return 2
    fi

    local count=$1
    case $count in
        '' | *[!0-9]*)
            __dslp_err "contest: not a problem count: $count"
            return 2
            ;;
    esac
    if [ "$count" -lt 1 ] || [ "$count" -gt 26 ]; then
        __dslp_err 'contest: problem count must be between 1 and 26'
        return 2
    fi

    local dir_name
    if ! __dslp_read_line 'contest name: ' dir_name; then
        __dslp_note 'contest: cancelled'
        return 1
    fi
    dir_name=$(__dslp_check_name "$dir_name") || return 2

    local dir=$DSLP_HOME/archive/contests/$dir_name
    if [ -e "$dir" ]; then
        __dslp_err "contest: $dir already exists"
        return 1
    fi

    local letters=ABCDEFGHIJKLMNOPQRSTUVWXYZ
    local -a names=()
    local i
    for ((i = 0; i < count; i++)); do
        names+=("${letters:i:1}")
    done

    local confirm='[ok]  create and start'
    local pick renamed dup
    while :; do
        if ! pick=$(printf '%s\n' "$confirm" "${names[@]}" |
            __dslp_pick 'rename>' --header="pick a name to change it, then $confirm"); then
            __dslp_note 'contest: cancelled'
            return 1
        fi
        if [ "$pick" = "$confirm" ]; then
            break
        fi

        local idx=-1
        for ((i = 0; i < ${#names[@]}; i++)); do
            if [ "${names[i]}" = "$pick" ]; then
                idx=$i
                break
            fi
        done
        if [ "$idx" -lt 0 ]; then
            continue
        fi

        if ! __dslp_read_line "rename ${names[idx]} to (empty keeps it): " renamed; then
            __dslp_note 'contest: cancelled'
            return 1
        fi
        if [ -z "$renamed" ]; then
            continue
        fi
        renamed=$(__dslp_check_name "$renamed") || continue

        dup=''
        for ((i = 0; i < ${#names[@]}; i++)); do
            if [ "$i" -ne "$idx" ] && [ "${names[i]}" = "$renamed" ]; then
                dup=$renamed
                break
            fi
        done
        if [ -n "$dup" ]; then
            __dslp_err "contest: $dup is already in the list"
            continue
        fi

        names[idx]=$renamed
    done

    if ! mkdir -p -- "$dir"; then
        __dslp_err "contest: cannot create $dir"
        return 1
    fi

    local name
    for name in "${names[@]}"; do
        if ! __dslp_write_default "$dir/$name.cpp"; then
            __dslp_err "contest: cannot write $dir/$name.cpp"
            return 1
        fi
    done

    local removed
    removed=$(__dslp_clear_slots)

    for name in "${names[@]}"; do
        if ! __dslp_link "$dir/$name.cpp" "$DSLP_HOME/slots/$name.cpp"; then
            __dslp_err "contest: cannot link slot $name"
            return 1
        fi
    done

    __dslp_note "contest: $dir_name with ${#names[@]} problem(s): ${names[*]} (cleared $removed old slot(s))"
}
