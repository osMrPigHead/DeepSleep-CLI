# part: cmd/ensure — make a slot exist as a plain, unbound file.
# Nothing is overwritten: an existing file, bound or not, is reported and kept, so
# `dslp ensure` is safe to fire blindly at a list of names before a round starts.
__dslp_cmd_ensure() {
    __dslp_require_home || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp ensure <name>'
        return 2
    fi

    local name slot
    name=$(__dslp_check_name "$1") || return 2
    slot=$DSLP_HOME/slots/$name.cpp

    if [ -L "$slot" ]; then
        __dslp_note "ensure: $name is already bound to $(__dslp_archive_rel "$(readlink -- "$slot")")"
        return 0
    fi
    if [ -e "$slot" ]; then
        __dslp_note "ensure: $name already exists, left untouched"
        return 0
    fi

    if ! mkdir -p -- "$DSLP_HOME/slots"; then
        __dslp_err "ensure: cannot create $DSLP_HOME/slots"
        return 1
    fi
    if ! __dslp_write_default "$slot"; then
        __dslp_err "ensure: cannot write $slot"
        return 1
    fi

    __dslp_note "ensure: created $name.cpp, not bound to archive"
}
