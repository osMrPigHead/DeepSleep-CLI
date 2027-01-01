# part: cmd/create — archive a brand new file built from a template, then bind a
# slot to it. The template comes from the top-level templates/ directory;
# archive/templates is just another archive category.
__dslp_cmd_create() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 1 ]; then
        __dslp_err 'usage: dslp create <name>'
        return 2
    fi

    local slot dir name template new
    slot=$(__dslp_slot_file "$1") || return 2

    dir=$(__dslp_browse dir "$DSLP_HOME/archive" 'archive dir>') || {
        __dslp_note 'create: cancelled'
        return 1
    }

    if ! __dslp_read_line 'new file name: ' name; then
        __dslp_note 'create: cancelled'
        return 1
    fi
    name=$(__dslp_check_name "$name") || return 2

    new=$dir/$name.cpp
    if [ -e "$new" ]; then
        __dslp_err "create: $new already exists"
        return 1
    fi

    template=$(__dslp_browse file "$DSLP_HOME/templates" 'template>' default.cpp) || {
        __dslp_note 'create: cancelled'
        return 1
    }

    if ! __dslp_render "$template" "$new"; then
        __dslp_note "create: aborted, $new not written"
        rm -f -- "$new"
        return 1
    fi
    if ! __dslp_link "$new" "$slot"; then
        __dslp_err "create: $new was created but cannot be linked to $slot"
        return 1
    fi

    __dslp_note "create: $(basename -- "${slot%.cpp}") -> ${new#"$DSLP_HOME"/}"
}
