# part: cmd/reset — reset a slot to the default template.
# The old name is unlinked: if it was hard-linked to archive/ the archive file
# survives untouched, but a plain slot holding unarchived work is overwritten.
__dslp_cmd_reset() {
    __dslp_require_home || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp reset <name>'
        return 2
    fi

    local name slot
    name=$(__dslp_check_name "$1") || return 2
    slot=$DSLP_HOME/slots/$name.cpp

    if [ ! -e "$slot" ]; then
        __dslp_err "reset: no such slot: $name"
        return 1
    fi

    if ! rm -f -- "$slot"; then
        __dslp_err "reset: cannot unlink $slot"
        return 1
    fi

    if ! __dslp_write_default "$slot"; then
        __dslp_err "reset: unlinked $name but cannot restore $slot"
        return 1
    fi

    __dslp_note "reset: $name restored from default.cpp"
}
