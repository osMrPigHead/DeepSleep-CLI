# part: cmd/start — bind a slot to a scratch file in inbox/.
# The slot is a hard link, so `dslp done` can move the inbox file into archive/
# afterwards and the slot keeps pointing at the very same inode.
#
# Leading `// dslp:` comment lines are offered as header directives once the
# binding succeeded. Only `// dslp: assign <slot> <archive>` is supported; the
# archive path is relative to archive/ (or absolute inside it) and both parts
# are required. Anything else warns and skips — directives never browse.
__dslp_cmd_start() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp start <slot>'
        return 2
    fi

    local slot file
    slot=$(__dslp_slot_file "$1") || return 2

    file=$(__dslp_browse file "$DSLP_HOME/inbox" 'inbox file>') || {
        __dslp_note "start: nothing selected, $slot left alone"
        return 1
    }

    if ! __dslp_link "$file" "$slot"; then
        __dslp_err "start: cannot link $slot to $file"
        return 1
    fi

    __dslp_note "start: $(basename -- "${slot%.cpp}") -> ${file#"$DSLP_HOME"/}"

    __dslp_cmd_start_header "$file"
}

__dslp_cmd_start_header() {
    local file=$1
    local -a directives=()
    local hline

    while IFS= read -r hline; do
        case $hline in
            '// dslp:'*)
                hline=${hline#'// dslp:'}
                __dslp_trim hline
                [ -n "$hline" ] && directives+=("$hline")
                ;;
            *)
                break
                ;;
        esac
    done < "$file"

    if [ "${#directives[@]}" -eq 0 ]; then
        return 0
    fi

    local d
    for d in "${directives[@]}"; do
        printf '  // dslp: %s\n' "$d" >&2
    done

    local ans
    if ! __dslp_read_line "run these ${#directives[@]} header command(s)? [y/N] " ans; then
        __dslp_note 'start: header commands skipped'
        return 0
    fi
    case $ans in
        [yY] | [yY][eE][sS]) ;;
        *)
            __dslp_note 'start: header commands skipped'
            return 0
            ;;
    esac

    for d in "${directives[@]}"; do
        __dslp_cmd_start_directive "$d"
    done
    return 0
}

__dslp_cmd_start_directive() {
    local line=$1
    local -a argv=()
    read -r -a argv <<< "$line"

    if [ "${#argv[@]}" -ne 3 ] || [ "${argv[0]}" != assign ]; then
        __dslp_err "start: unsupported directive: $line"
        return 1
    fi

    local name target
    if ! name=$(__dslp_check_name "${argv[1]}"); then
        __dslp_err "start: bad slot name in directive: $line"
        return 1
    fi

    case ${argv[2]} in
        /*) target=${argv[2]} ;;
        *)  target=$DSLP_HOME/archive/${argv[2]} ;;
    esac
    if ! target=$(realpath -- "$target" 2>/dev/null); then
        __dslp_err "start: no such archive file: ${argv[2]}"
        return 1
    fi
    case $target/ in
        "$DSLP_HOME"/archive/*) ;;
        *)
            __dslp_err "start: directive path outside archive/: ${argv[2]}"
            return 1
            ;;
    esac
    if [ ! -f "$target" ]; then
        __dslp_err "start: not a file: ${argv[2]}"
        return 1
    fi

    if ! __dslp_link "$target" "$DSLP_HOME/slots/$name.cpp"; then
        __dslp_err "start: cannot bind slot $name"
        return 1
    fi
    __dslp_note "start: assigned $name -> ${target#"$DSLP_HOME"/}"
}
