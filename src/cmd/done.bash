# part: cmd/done — move an inbox file into archive/, keeping its inode.
# mv within one filesystem is a rename, so slots hard-linked to that inode stay
# valid: solving, filing away and unbinding never part.
__dslp_cmd_done() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 0 ]; then
        __dslp_err 'usage: dslp done'
        return 2
    fi

    local file dir base dest name
    file=$(__dslp_browse file "$DSLP_HOME/inbox" 'inbox file>') || {
        __dslp_note 'done: cancelled'
        return 1
    }

    dir=$(__dslp_browse dir "$DSLP_HOME/archive" 'archive dir>') || {
        __dslp_note 'done: cancelled'
        return 1
    }

    base=$(basename -- "$file")
    dest=$dir/$base
    if [ -e "$dest" ]; then
        if ! __dslp_read_line "done: $base exists, new file name (empty cancels): " name; then
            __dslp_note 'done: cancelled'
            return 1
        fi
        if [ -z "$name" ]; then
            __dslp_note 'done: cancelled'
            return 1
        fi
        name=$(__dslp_check_name "$name") || return 2
        dest=$dir/$name.cpp
        if [ -e "$dest" ]; then
            __dslp_err "done: $dest already exists"
            return 1
        fi
    fi

    if ! mv -- "$file" "$dest"; then
        __dslp_err "done: cannot move $file to $dest"
        return 1
    fi

    __dslp_note "done: ${file#"$DSLP_HOME"/} -> ${dest#"$DSLP_HOME"/}"
}
