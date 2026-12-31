# part: cmd/releaseall — dslp release-all: release every bound slot in one go.
# The dispatcher strips the hyphen, so release-all resolves to this function.
# Unbound slots are left alone, same as release would.
__dslp_cmd_releaseall() {
    __dslp_require_home || return 1

    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp release-all'
        return 2
    fi

    local -a bound=()
    local entry
    for entry in "$DSLP_HOME"/slots/*; do
        [ -L "$entry" ] && bound+=("$entry")
    done

    if [ "${#bound[@]}" -eq 0 ]; then
        __dslp_note 'release-all: no bound slots'
        return 0
    fi

    local name rc=0
    for entry in "${bound[@]}"; do
        name=${entry##*/}
        name=${name%.cpp}
        __dslp_cmd_release "$name" || rc=1
    done

    return $rc
}
