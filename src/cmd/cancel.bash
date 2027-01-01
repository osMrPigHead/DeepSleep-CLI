# part: cmd/cancel — drop an inbox file for good.
# Only the inbox name disappears; slots hard-linked to that inode keep the content.
__dslp_cmd_cancel() {
    __dslp_require_home || return 1
    __dslp_require_fzf || return 1

    if [ "$#" -ne 0 ]; then
        __dslp_err 'usage: dslp cancel'
        return 2
    fi

    local file
    file=$(__dslp_browse file "$DSLP_HOME/inbox" 'inbox file>') || {
        __dslp_note 'cancel: cancelled'
        return 1
    }

    if ! rm -f -- "$file"; then
        __dslp_err "cancel: cannot delete $file"
        return 1
    fi

    __dslp_note "cancel: deleted ${file#"$DSLP_HOME"/}"
}
