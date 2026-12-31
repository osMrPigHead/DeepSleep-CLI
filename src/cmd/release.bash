# part: cmd/release — unbind a slot, keeping a writable file in its place.
# An unbound slot may hold real work, so release only ever touches symlinks.
__dslp_cmd_release() {
    __dslp_require_home || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp release <name>'
        return 2
    fi

    local name slot was
    name=$(__dslp_check_name "$1") || return 2
    slot=$DSLP_HOME/slots/$name.cpp

    if [ ! -L "$slot" ]; then
        if [ -e "$slot" ]; then
            __dslp_note "release: $name is not bound to archive, left as is"
            return 0
        fi
        __dslp_err "release: no such slot: $name"
        return 1
    fi

    was=$(__dslp_archive_rel "$(readlink -- "$slot")")

    if ! rm -f -- "$slot"; then
        __dslp_err "release: cannot unlink $slot"
        return 1
    fi

    if ! __dslp_write_default "$slot"; then
        __dslp_err "release: unlinked $name but cannot restore $slot"
        return 1
    fi

    __dslp_note "release: $name detached from $was, recreated from default.cpp"
}
