# part: cmd/assign — bind a slot to an existing archived file.
# Whatever the slot held before is replaced without asking: that is the point of
# assign, and the previous content was either a bound file or scratch.
__dslp_cmd_assign() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp assign <name>'
        return 2
    fi

    local slot target
    slot=$(__dslp_slot_file "$1") || return 2

    target=$(__dslp_browse file "$DSLP_HOME/archive" 'archive file>')
    if [ -z "$target" ]; then
        __dslp_note "assign: nothing selected, $slot left alone"
        return 1
    fi

    if ! __dslp_link "$target" "$slot"; then
        __dslp_err "assign: cannot link $slot to $target"
        return 1
    fi

    __dslp_note "assign: $(basename -- "${slot%.cpp}") -> ${target#"$DSLP_HOME"/}"
}
