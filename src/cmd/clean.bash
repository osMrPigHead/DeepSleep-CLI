# part: cmd/clean — empty slots/ without touching archive/.
__dslp_cmd_clean() {
    __dslp_require_home || return 1

    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp clean'
        return 2
    fi

    local removed
    removed=$(__dslp_clear_slots)

    __dslp_note "clean: removed $removed slot(s)"
}
