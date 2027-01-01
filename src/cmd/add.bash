# part: cmd/add — seed a brand new scratch file inside inbox/.
__dslp_cmd_add() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 0 ]; then
        __dslp_err 'usage: dslp add'
        return 2
    fi

    local dir name template new
    dir=$(__dslp_browse dir "$DSLP_HOME/inbox" 'inbox dir>') || {
        __dslp_note 'add: cancelled'
        return 1
    }

    if ! __dslp_read_line 'new file name: ' name; then
        __dslp_note 'add: cancelled'
        return 1
    fi
    name=$(__dslp_check_name "$name") || return 2

    new=$dir/$name.cpp
    if [ -e "$new" ]; then
        __dslp_err "add: $new already exists"
        return 1
    fi

    template=$(__dslp_browse file "$DSLP_HOME/templates" 'template>' inbox.cpp) || {
        __dslp_note 'add: cancelled'
        return 1
    }

    if ! __dslp_render "$template" "$new"; then
        __dslp_note "add: aborted, $new not written"
        rm -f -- "$new"
        return 1
    fi

    __dslp_note "add: created ${new#"$DSLP_HOME"/}"
}
