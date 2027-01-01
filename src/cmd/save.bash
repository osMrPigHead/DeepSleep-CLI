# part: cmd/save — archive what a slot holds right now.
# Links the slot's inode into archive/ under a chosen folder and name; the slot
# stays bound to the same file. Nothing moves, so no name in archive/ is replaced.
__dslp_cmd_save() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp save <slot>'
        return 2
    fi

    local slot dir name new
    slot=$(__dslp_slot_file "$1") || return 2

    if [ ! -e "$slot" ]; then
        __dslp_err "save: no such slot: $1"
        return 1
    fi

    dir=$(__dslp_browse dir "$DSLP_HOME/archive" 'archive dir>') || {
        __dslp_note 'save: cancelled'
        return 1
    }

    if ! __dslp_read_line 'archive file name: ' name; then
        __dslp_note 'save: cancelled'
        return 1
    fi
    name=$(__dslp_check_name "$name") || return 2

    new=$dir/$name.cpp
    if [ -e "$new" ]; then
        __dslp_err "save: $new already exists"
        return 1
    fi

    if ! ln -- "$slot" "$new"; then
        __dslp_err "save: cannot link $slot to $new"
        return 1
    fi

    __dslp_note "save: $(basename -- "${slot%.cpp}") -> ${new#"$DSLP_HOME"/}"
}
