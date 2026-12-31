# part: lib/input — a line reader that treats ESC as "abort".
#
# bash's own editing cannot do this: `read -e` hands ESC to readline, which eats it
# as a meta prefix, so the caller never learns the key was pressed. Plain `read`
# keeps ESC as a byte but only after Enter. Reading one character at a time lets a
# lone ESC abort immediately, while ESC [ … still gets swallowed as an arrow key.

__DSLP_ESC=$'\x1b'

# __dslp_read_line <prompt> <result-variable>
# 0 = a line was typed (possibly empty), 1 = aborted with ESC or Ctrl-D. Ctrl-C is
# not caught here: the tty turns it into a signal that ends the whole command.
__dslp_read_line() {
    local prompt=$1 dest=$2 line='' ch next rc

    if [ ! -t 0 ]; then
        # No terminal: read a line, and treat an ESC byte in it as an abort. This is
        # also the path scripted input takes, which keeps cancellation testable.
        if ! IFS= read -r line; then
            return 1
        fi
        case $line in
            *"$__DSLP_ESC"*) return 1 ;;
        esac
        printf -v "$dest" '%s' "$line"
        return 0
    fi

    printf '%s' "$prompt" >&2

    while true; do
        # `-t 1` makes a timeout indistinguishable from EOF unless the status is read
        # directly, so no `!` here: it would collapse the code to 1.
        IFS= read -rsn1 -t 1 ch
        rc=$?
        if [ "$rc" -ne 0 ]; then
            if [ "$rc" -gt 128 ]; then
                continue
            fi
            printf '\n' >&2
            return 1
        fi

        case $ch in
            '' | $'\r' | $'\n')
                # The line discipline swallows CR/LF as read's delimiter, so Enter
                # usually shows up here as an empty character.
                printf '\n' >&2
                break
                ;;
            $'\x04')
                printf '\n' >&2
                return 1
                ;;
            "$__DSLP_ESC")
                if ! IFS= read -rsn1 -t 0.05 next; then
                    printf '\n' >&2
                    return 1
                fi
                case $next in
                    '[' | 'O')
                        while IFS= read -rsn1 -t 0.05 next; do
                            case $next in
                                [a-zA-Z]) break ;;
                            esac
                        done
                        ;;
                esac
                ;;
            $'\x7f' | $'\x08')
                if [ -n "$line" ]; then
                    line=${line%?}
                    printf '\b \b' >&2
                fi
                ;;
            $'\x15')
                while [ -n "$line" ]; do
                    line=${line%?}
                    printf '\b \b' >&2
                done
                ;;
            *)
                case $ch in
                    [[:print:]])
                        line+=$ch
                        printf '%s' "$ch" >&2
                        ;;
                esac
                ;;
        esac
    done

    printf -v "$dest" '%s' "$line"
}
