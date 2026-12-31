# part: lib/prompt — shows dslp state in front of the normal prompt.
#
# PS1 is rebuilt before every prompt rather than patched once, so `dslp
# deactivate` restores the original look with no bookkeeping. __DSLP_PS1_BASE has
# to be captured while the profile's own PS1 assignment is already in effect,
# which is why install.sh appends the source block at the end of .bashrc.

__dslp_install_prompt_hook() {
    if [ -z "${__DSLP_PS1_BASE:-}" ]; then
        # PS1 is unset in a non-interactive shell, which a sourced library has to
        # survive even under set -u.
        __DSLP_PS1_BASE=${PS1-}
    fi

    case ";${PROMPT_COMMAND:-};" in
        *';__dslp_prompt;'*) return 0 ;;
    esac

    PROMPT_COMMAND="__dslp_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
}

__dslp_prompt() {
    if [ -z "${__DSLP_PS1_BASE+x}" ]; then
        return 0
    fi

    local badge='' entry linked=0 total=0

    if [ -n "${DSLP_HOME:-}" ]; then
        if [ -d "$DSLP_HOME/slots" ]; then
            for entry in "$DSLP_HOME"/slots/*; do
                [ -e "$entry" ] || [ -L "$entry" ] || continue
                total=$((total + 1))
                if [ -L "$entry" ]; then
                    linked=$((linked + 1))
                fi
            done
            # Single quotes keep \[ and \e as prompt-escape text: PS1 is expanded
            # again at draw time, and a raw ESC here would leak into the line width.
            badge='\[\e[01;35m\][dslp:'"${DSLP_HOME##*/}"' '"$linked/$total"']\[\e[0m\] '
        else
            badge='\[\e[01;31m\][dslp:stale]\[\e[0m\] '
        fi
    fi

    PS1="$badge$__DSLP_PS1_BASE"
}
