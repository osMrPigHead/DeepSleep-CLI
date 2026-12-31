# part: cmd/remove — drop one slot; the archived file it pointed at stays.
__dslp_cmd_remove() {
    __dslp_require_home || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp remove <name>'
        return 2
    fi

    local name slot
    name=$(__dslp_check_name "$1") || return 2
    slot=$DSLP_HOME/slots/$name.cpp

    if [ ! -e "$slot" ] && [ ! -L "$slot" ]; then
        __dslp_note "remove: $name is not a slot"
        return 0
    fi

    local bound=''
    if [ -L "$slot" ]; then
        bound=" ($(__dslp_archive_rel "$(readlink -- "$slot")"))"
    fi

    if ! rm -f -- "$slot"; then
        __dslp_err "remove: cannot delete $slot"
        return 1
    fi

    __dslp_note "remove: deleted $name$bound, archive untouched"
}
