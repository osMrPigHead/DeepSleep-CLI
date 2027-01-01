# part: lib/util — shared helpers for every command.
#
# Naming contract for the whole tree: a slot argument such as `A` always means
# $DSLP_HOME/slots/A.cpp, and every binding is a hard link (ln), so the slot file
# and its archive file are the same inode until something unlinks one of the names.

__dslp_err() {
    printf 'dslp: %s\n' "$*" >&2
}

__dslp_note() {
    printf 'dslp: %s\n' "$*"
}

__dslp_require_home() {
    if [ -z "${DSLP_HOME:-}" ]; then
        __dslp_err "no active workspace: run 'dslp init' or 'dslp new <dir>' first"
        return 1
    fi
    if [ ! -d "$DSLP_HOME/slots" ] || [ ! -d "$DSLP_HOME/archive" ]; then
        __dslp_err "stale DSLP_HOME ($DSLP_HOME): 'dslp init' to adopt this directory, or 'dslp deactivate'"
        return 1
    fi
}

__dslp_require_fzf() {
    if ! command -v fzf >/dev/null 2>&1; then
        __dslp_err 'this command needs fzf, but it is not in PATH'
        return 1
    fi
}

# Normalizes a user-supplied slot or file name (accepts `A` or `A.cpp`) and echoes
# the bare form. Names become file names, so path separators and dot-prefixed names
# are rejected; the latter would also vanish from the slots glob.
__dslp_check_name() {
    __dslp_check_dirname "${1%.cpp}"
}

# Same rules, for directory names, which keep whatever extension they were given.
__dslp_check_dirname() {
    local name=${1:-}

    if [ -z "$name" ]; then
        __dslp_err 'empty name'
        return 1
    fi
    case $name in
        */*)
            __dslp_err "name must not contain '/': $name"
            return 1
            ;;
        .*)
            __dslp_err "name must not start with '.': $name"
            return 1
            ;;
    esac

    printf '%s' "$name"
}

__dslp_slot_file() {
    local name
    name=$(__dslp_check_name "${1:-}") || return 1

    printf '%s/%s.cpp' "$DSLP_HOME/slots" "$name"
}

# Replaces whatever the slot currently is with a hard link to target. The link
# only exists while both names are around, so slots/ and archive/ must share a
# filesystem — which they do inside one workspace.
__dslp_link() {
    local target=$1 slot=$2

    mkdir -p -- "$(dirname -- "$slot")" || return 1
    rm -f -- "$slot" || return 1
    ln -- "$target" "$slot"
}

# Prints the number of slots removed. Shared by `clear` and `contest` so neither
# command has to reach into another command's implementation.
__dslp_clear_slots() {
    local removed=0 entry

    for entry in "$DSLP_HOME"/slots/*; do
        [ -e "$entry" ] || continue
        rm -f -- "$entry" && removed=$((removed + 1))
    done

    printf '%s' "$removed"
}

# Candidate lines come in on stdin, the chosen line goes out on stdout.
# Extra arguments are forwarded to fzf, so callers pick their own preview: use the
# {+} placeholder for a quoted path, since {q} is fzf's query string instead.
__dslp_pick() {
    local prompt=$1
    shift

    fzf --prompt="$prompt " --height=60% --reverse --border "$@"
}

__dslp_default_template() {
    printf '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n\n    return 0;\n}\n'
}

__dslp_default_cmakelists() {
    printf 'cmake_minimum_required(VERSION 3.28)\nproject(deepsleep)\n\nset(CMAKE_CXX_STANDARD 23)\n\nfile(GLOB_RECURSE SRC_FILES CONFIGURE_DEPENDS\n        "${CMAKE_CURRENT_SOURCE_DIR}/slots/*.cpp"\n)\n\nforeach(SRC ${SRC_FILES})\n    get_filename_component(TARGET_NAME ${SRC} NAME_WE)\n    add_executable(${TARGET_NAME} ${SRC})\nendforeach()\n'
}

__dslp_default_clion_terminal() {
    printf '#!/usr/bin/env bash\n\nif [ -f ~/.bashrc ]; then\n    source ~/.bashrc\nfi\n\ndslp init\n'
}

# The inbox seed template: its loop renders `// dslp: assign` header directives,
# which dslp start replays when the scratch file moves into a slot.
__dslp_default_inbox_template() {
    printf '{{loop When started}}\n// dslp: assign {{Assign to slot:slot}} {{Assign from archive:archive}}\n{{endloop}}\n// {{Description|no description.}}\n#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n\n    return 0;\n}\n'
}

# Seeds a file from templates/default.cpp, falling back to the built-in content when
# the user deleted or never had that template. Template placeholders are filled
# interactively (a no-op when the seed contains none).
__dslp_write_default() {
    local dest=$1 seed

    if [ -n "${DSLP_HOME:-}" ]; then
        seed=$DSLP_HOME/templates/default.cpp
        if [ -f "$seed" ]; then
            __dslp_render "$seed" "$dest"
            return
        fi
    fi

    __dslp_default_template > "$dest"
}
