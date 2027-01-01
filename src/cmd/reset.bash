# part: cmd/reset — reset a slot to the default template.
# The old name is unlinked: if it was hard-linked to archive/ the archive file
# survives untouched, but a plain slot holding unarchived work is overwritten.
# Rendering happens against a scratch name first, so an ESC in the placeholder
# prompts leaves the slot exactly as it was.
__dslp_cmd_reset() {
    __dslp_require_home || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp reset <slot>'
        return 2
    fi

    local name slot tmp
    name=$(__dslp_check_name "$1") || return 2
    slot=$DSLP_HOME/slots/$name.cpp
    tmp=$DSLP_HOME/slots/.$name.cpp.resetting

    if [ ! -e "$slot" ]; then
        __dslp_err "reset: no such slot: $name"
        return 1
    fi

    if ! __dslp_write_default "$tmp"; then
        rm -f -- "$tmp"
        __dslp_note "reset: cancelled, $name unchanged"
        return 1
    fi

    if ! mv -f -- "$tmp" "$slot"; then
        rm -f -- "$tmp"
        __dslp_err "reset: cannot restore $slot"
        return 1
    fi

    __dslp_note "reset: $name restored from default.cpp"
}
