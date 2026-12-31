# part: cmd/resetall — reset every slot in one go.
# __dslp_cmd_reset for each file in slots/, so the same caveat applies: plain
# slots holding unarchived work are overwritten with the default template.
__dslp_cmd_resetall() {
    __dslp_require_home || return 1

    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp resetall'
        return 2
    fi

    local -a slots=()
    local entry
    for entry in "$DSLP_HOME"/slots/*; do
        [ -e "$entry" ] && slots+=("$entry")
    done

    if [ "${#slots[@]}" -eq 0 ]; then
        __dslp_note 'resetall: no slots'
        return 0
    fi

    local name rc=0
    for entry in "${slots[@]}"; do
        name=${entry##*/}
        name=${name%.cpp}
        __dslp_cmd_reset "$name" || rc=1
    done

    return $rc
}
