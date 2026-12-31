# part: main — the entry point, sourced last.
#
# Subcommands are resolved by function name, so dropping a new src/cmd/foo.bash
# that defines __dslp_cmd_foo is all it takes; there is no table to keep in sync.
dslp() {
    local sub=${1:-help}
    if [ "$#" -gt 0 ]; then
        shift
    fi

    case $sub in
        -h | --help | help)
            __dslp_cmd_help
            return 0
            ;;
        -v | --version)
            printf 'dslp %s\n' "$__DSLP_VERSION"
            return 0
            ;;
    esac

    local fn=__dslp_cmd_${sub//[^a-z]/}
    if ! declare -F "$fn" >/dev/null; then
        __dslp_err "unknown command: $sub"
        __dslp_cmd_help >&2
        return 2
    fi

    "$fn" "$@"
}

__dslp_install_prompt_hook
