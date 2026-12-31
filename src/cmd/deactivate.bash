# part: cmd/deactivate — forget the workspace, keep the files and the directory.
__dslp_cmd_deactivate() {
    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp deactivate'
        return 2
    fi

    if [ -z "${DSLP_HOME:-}" ]; then
        __dslp_note 'no active workspace'
        return 0
    fi

    unset DSLP_HOME
    __dslp_note 'dslp deactivated'
}
