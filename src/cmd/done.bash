# part: cmd/done — move an inbox file into archive/, keeping its inode.
# mv within one filesystem is a rename, so slots hard-linked to that inode stay
# valid: solving, filing away and unbinding never part.
#
# The archive file name is always asked. Without a clash the original name is the
# default (empty takes it); with a clash the field behaves like a required
# template field: empty re-asks instead of cancelling.
__dslp_cmd_done() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 0 ]; then
        __dslp_err 'usage: dslp done'
        return 2
    fi

    local file dir base name ans dest clash
    file=$(__dslp_browse file "$DSLP_HOME/inbox" 'inbox file>') || {
        __dslp_note 'done: cancelled'
        return 1
    }

    dir=$(__dslp_browse dir "$DSLP_HOME/archive" 'archive dir>') || {
        __dslp_note 'done: cancelled'
        return 1
    }

    base=$(basename -- "$file")
    clash=''
    [ -e "$dir/$base" ] && clash=1

    while :; do
        if [ -n "$clash" ]; then
            __dslp_read_line "  archive file name: " ans || {
                __dslp_note 'done: cancelled'
                return 1
            }
            if [ -z "$ans" ]; then
                __dslp_note 'done: a file name is required (empty does not cancel)'
                continue
            fi
        else
            __dslp_read_line "  archive file name ($base): " ans || {
                __dslp_note 'done: cancelled'
                return 1
            }
            if [ -z "$ans" ]; then
                dest=$dir/$base
                break
            fi
        fi

        if ! name=$(__dslp_check_name "$ans"); then
            continue
        fi
        dest=$dir/$name.cpp
        if [ -e "$dest" ]; then
            __dslp_note "done: $name.cpp exists there, pick another name"
            continue
        fi
        break
    done

    if ! mv -- "$file" "$dest"; then
        __dslp_err "done: cannot move $file to $dest"
        return 1
    fi

    __dslp_note "done: ${file#"$DSLP_HOME"/} -> ${dest#"$DSLP_HOME"/}"
}
