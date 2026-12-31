# part: cmd/list — what is bound where, derived from the symlinks themselves.
# No state file: slots/A.cpp being a link into archive is the whole record.
__dslp_cmd_list() {
    __dslp_require_home || return 1

    if [ "$#" -gt 0 ]; then
        __dslp_err 'usage: dslp list'
        return 2
    fi

    local -a raw=() sorted=()
    local entry base name link width=4

    for entry in "$DSLP_HOME"/slots/*; do
        [ -e "$entry" ] || [ -L "$entry" ] || continue
        base=${entry##*/}
        name=${base%.cpp}
        if [ -L "$entry" ]; then
            link=$(__dslp_archive_rel "$(readlink -- "$entry")")
        else
            link='<none>'
        fi
        raw+=("$name"$'\t'"$link")
    done

    if [ "${#raw[@]}" -eq 0 ]; then
        __dslp_note "no slots in $DSLP_HOME/slots"
        return 0
    fi

    mapfile -t sorted < <(printf '%s\n' "${raw[@]}" | LC_ALL=C sort -t$'\t' -k1,1V)

    local line
    for line in "${sorted[@]}"; do
        name=${line%%$'\t'*}
        if [ "${#name}" -gt "$width" ]; then
            width=${#name}
        fi
    done

    local fmt="%-$((width + 1))s  %s"$'\n'
    printf "$fmt" NAME LINK
    for line in "${sorted[@]}"; do
        printf "$fmt" "${line%%$'\t'*}" "${line#*$'\t'}"
    done
}
