# part: cmd/new — create a workspace somewhere else and activate it in place.
# cd is only possible because dslp is a sourced shell function.
__dslp_cmd_new() {
    if [ "$#" -ne 1 ] || [ -z "$1" ]; then
        __dslp_err 'usage: dslp new <workspace-dir>'
        return 2
    fi

    if ! mkdir -p -- "$1"; then
        __dslp_err "new: cannot create $1"
        return 1
    fi
    if ! cd -- "$1"; then
        __dslp_err "new: cannot enter $1"
        return 1
    fi

    __dslp_cmd_init
}
