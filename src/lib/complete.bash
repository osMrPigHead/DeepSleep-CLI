# part: lib/complete — tab completion for dslp.
#
# The command list is read back from the live __dslp_cmd_* definitions rather than a
# second table, so completion cannot fall behind the commands that actually exist.
# Which commands take a slot name is written out in the case below: that is intent,
# not structure, and getting it wrong only means no candidates for one command.

__dslp_commands() {
    declare -F |
        sed -n 's/^declare -f __dslp_cmd_//p' |
        grep -E '^[a-z]+$' |
        LC_ALL=C sort
}

_dslp_complete() {
    local cur=${COMP_WORDS[COMP_CWORD]:-} sub='' word i slot
    local -a candidates=()

    for ((i = 1; i < COMP_CWORD; i++)); do
        word=${COMP_WORDS[i]:-}
        case $word in
            '' | -*) continue ;;
            *)
                sub=$word
                break
                ;;
        esac
    done

    if [ -z "$sub" ]; then
        while IFS= read -r word; do
            [ -n "$word" ] && candidates+=("$word")
        done < <(__dslp_commands)
        COMPREPLY=($(compgen -W "${candidates[*]}" -- "$cur"))
        return 0
    fi

    case $sub in
        new)
            COMPREPLY=($(compgen -d -- "$cur"))
            ;;
        contest)
            COMPREPLY=($(compgen -W "$(seq -s ' ' 1 26)" -- "$cur"))
            ;;
        assign | create | ensure | release | remove)
            if [ -n "${DSLP_HOME:-}" ] && [ -d "$DSLP_HOME/slots" ]; then
                for slot in "$DSLP_HOME"/slots/*; do
                    [ -e "$slot" ] || [ -L "$slot" ] || continue
                    slot=${slot##*/}
                    candidates+=("$slot" "${slot%.cpp}")
                done
            fi
            COMPREPLY=($(compgen -W "${candidates[*]}" -- "$cur"))
            ;;
        *)
            COMPREPLY=()
            ;;
    esac
}

if [ -n "${BASH_VERSION:-}" ]; then
    complete -F _dslp_complete dslp 2>/dev/null || true
fi
