# part: cmd/init — lay down the skeleton and adopt the current directory.
# Idempotent: existing directories, an existing templates/default.cpp, an existing
# CMakeLists.txt and an existing .clion-terminal.sh are left alone, so re-running
# init never destroys templates or build files you have edited.
__dslp_cmd_init() {
    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp init'
        return 2
    fi

    local root
    root=$(pwd -P) || return 1

    if ! mkdir -p -- \
        "$root/slots" \
        "$root/inbox" \
        "$root/archive/contests" \
        "$root/archive/practice" \
        "$root/archive/templates" \
        "$root/templates"; then
        __dslp_err "init: cannot create the skeleton in $root"
        return 1
    fi

    if [ ! -f "$root/templates/default.cpp" ]; then
        if ! __dslp_default_template > "$root/templates/default.cpp"; then
            __dslp_err 'init: cannot write templates/default.cpp'
            return 1
        fi
    fi

    if [ ! -f "$root/templates/inbox.cpp" ]; then
        if ! __dslp_default_inbox_template > "$root/templates/inbox.cpp"; then
            __dslp_err 'init: cannot write templates/inbox.cpp'
            return 1
        fi
    fi

    if [ ! -f "$root/CMakeLists.txt" ]; then
        if ! __dslp_default_cmakelists > "$root/CMakeLists.txt"; then
            __dslp_err 'init: cannot write CMakeLists.txt'
            return 1
        fi
    fi

    if [ ! -f "$root/.clion-terminal.sh" ]; then
        if ! __dslp_default_clion_terminal > "$root/.clion-terminal.sh"; then
            __dslp_err 'init: cannot write .clion-terminal.sh'
            return 1
        fi
        chmod +x -- "$root/.clion-terminal.sh"
    fi

    export DSLP_HOME="$root"
    __dslp_note "workspace ready at $DSLP_HOME"
}
