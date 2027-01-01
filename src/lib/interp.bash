# part: lib/interp — fill {{...}} placeholders when a file is created from a template.
#
# Grammar (all on the text between the braces, spaces around it are trimmed):
#   {{name}}             required text field; empty answers re-ask, never cancel
#   {{name|default}}     text field; empty answer takes the default
#   {{name:slot}}        slot name: typed, or TAB to pick existing slots in fzf
#   {{name:archive}}     fzf over archive/, value is the archive-relative path
#   {{name:inbox}}       same, browsing inbox/
#   {{loop Title}}       line-marked loop block, closed by {{endloop}}, never nested
# Unknown shapes fail validation before a single question is asked.
#
# Everything renders in memory and is written only at the very end, so an ESC at
# any prompt leaves no half-filled file behind. Rendering runs as one shell —
# fills append to __DSLP_ACC instead of being captured through $(...) — because
# the slot-default state and the top-level answer cache must survive across the
# many segments one template renders into.

# Trim leading and trailing whitespace in place: __dslp_trim <varname>.
__dslp_trim() {
    local __ref=$1 __v=${!1}
    __v=${__v#"${__v%%[![:space:]]*}"}
    __v=${__v%"${__v##*[![:space:]]}"}
    printf -v "$__ref" '%s' "$__v"
}

# Parses the inside of one {{...}} into __DSLP_T_NAME / __DSLP_T_TYPE /
# __DSLP_T_DEFAULT. Returns 1 on any shape the grammar rejects.
__dslp_tpl_parse_token() {
    local raw=$1 name type='' default=''

    __dslp_trim raw
    case $raw in
        '' | *'{'* | *'}'*)
            return 1
            ;;
    esac

    case ${raw##*:} in
        slot | archive | inbox)
            [[ $raw == *:* ]] || return 1
            type=${raw##*:}
            name=${raw%:*}
            [[ $name == *'|'* ]] && return 1
            ;;
        *)
            name=$raw
            if [[ $name == *'|'* ]]; then
                default=${name#*'|'}
                name=${name%%'|'*}
            fi
            ;;
    esac

    __dslp_trim name
    __dslp_trim default
    case $name in
        '' | *':'* | *'|'*)
            return 1
            ;;
        loop | 'loop '* | endloop)
            return 1
            ;;
    esac

    __DSLP_T_NAME=$name
    __DSLP_T_TYPE=$type
    __DSLP_T_DEFAULT=$default
}

# Structural check of the whole template: loop pairing, no nesting, every token
# parseable. Runs before anything is asked or written.
__dslp_tpl_validate() {
    local content=$1
    local line rest m depth=''

    while IFS= read -r line; do
        if [[ $line =~ ^[[:space:]]*\{\{loop[[:space:]]+([^{}|:]+)\}\}[[:space:]]*$ ]]; then
            if [ -n "$depth" ]; then
                __dslp_err 'interp: nested {{loop}}'
                return 1
            fi
            depth=$line
            continue
        fi
        if [[ $line =~ ^[[:space:]]*\{\{endloop\}\}[[:space:]]*$ ]]; then
            if [ -z "$depth" ]; then
                __dslp_err 'interp: {{endloop}} without {{loop}}'
                return 1
            fi
            depth=''
            continue
        fi

        rest=$line
        while [[ $rest =~ \{\{([^{}]*)\}\} ]]; do
            m=${BASH_REMATCH[1]}
            if ! __dslp_tpl_parse_token "$m"; then
                __dslp_err "interp: bad placeholder: {{$m}}"
                return 1
            fi
            rest=${rest#*"$m"}
        done
    done <<< "${content%$'\n'}"

    if [ -n "$depth" ]; then
        __dslp_err 'interp: {{loop}} without {{endloop}}'
        return 1
    fi
}

# The sorted names of the slots that exist right now; doubles as the TAB picker's
# candidates and as the pool the :slot default is drawn from.
__dslp_slot_names() {
    local entry
    for entry in "$DSLP_HOME"/slots/*; do
        [ -e "$entry" ] || continue
        entry=${entry##*/}
        printf '%s\n' "${entry%.cpp}"
    done | LC_ALL=C sort -V
}

# The next default after the value just filled: the first existing slot that
# sorts strictly after it, empty when none does. So typing B over A..F offers C
# next, and a name outside the pool still resumes it at the right place.
__dslp_slot_advance() {
    local after=$1 entry

    __DSLP_SLOT_NEXT=''
    for entry in "${__DSLP_SLOT_QUEUE[@]}"; do
        [ "$entry" = "$after" ] && continue
        if [ "$(printf '%s\n%s\n' "$after" "$entry" | LC_ALL=C sort -V | head -n1)" = "$after" ]; then
            __DSLP_SLOT_NEXT=$entry
            return 0
        fi
    done
}

__dslp_fill_text() {
    local name=$1 default=$2 ans

    while :; do
        if [ -n "$default" ]; then
            __dslp_read_line "  $name ($default): " ans || return 1
            [ -n "$ans" ] || ans=$default
        else
            __dslp_read_line "  $name: " ans || return 1
            if [ -z "$ans" ]; then
                __dslp_note "$name: a value is required (empty does not cancel)"
                continue
            fi
        fi
        __DSLP_FILLED=$ans
        return 0
    done
}

# Offers __DSLP_SLOT_NEXT as the default and, once a name is in, re-anchors that
# default to the first existing slot sorting after it.
__dslp_fill_slot() {
    local name=$1 ans checked

    while :; do
        if [ -n "$__DSLP_SLOT_NEXT" ]; then
            __dslp_read_line "  $name ($__DSLP_SLOT_NEXT, tab=choose): " ans __dslp_slot_names || return 1
            [ -n "$ans" ] || ans=$__DSLP_SLOT_NEXT
        else
            __dslp_read_line "  $name: " ans || return 1
        fi

        if [ -z "$ans" ]; then
            __dslp_note "$name: no slots left to offer, type a name"
            continue
        fi
        if ! checked=$(__dslp_check_name "$ans"); then
            continue
        fi
        __DSLP_FILLED=$checked
        __dslp_slot_advance "$checked"
        return 0
    done
}

__dslp_fill_browse() {
    local name=$1 root=$2 picked

    picked=$(__dslp_browse file "$root" "$name>") || return 1
    __DSLP_FILLED=${picked#"$root/"}
}

# Asks every distinct token in one stretch of lines (first-appearance order),
# substitutes them and appends the result to __DSLP_ACC. persistent=1 consults and
# updates the render-wide top cache, so a token that appears in more than one
# top-level stretch is only asked once.
__dslp_tpl_fill_segment() {
    local content=$1 persistent=${2:-0}
    local -A cache=()
    local -a order=()
    local line rest m raw

    while IFS= read -r line; do
        rest=$line
        while [[ $rest =~ \{\{([^{}]*)\}\} ]]; do
            m=${BASH_REMATCH[0]}
            raw=${BASH_REMATCH[1]}
            if [ -z "${cache[$raw]+x}" ]; then
                cache[$raw]=''
                order+=("$raw")
            fi
            rest=${rest#*"$m"}
        done
    done <<< "${content%$'\n'}"

    for raw in "${order[@]}"; do
        if [ "$persistent" = 1 ] && [ -n "${__DSLP_TOPCACHE[$raw]+x}" ]; then
            cache[$raw]=${__DSLP_TOPCACHE[$raw]}
            continue
        fi
        __dslp_tpl_parse_token "$raw" || return 1
        case $__DSLP_T_TYPE in
            slot)
                __dslp_fill_slot "$__DSLP_T_NAME" || return 1
                ;;
            archive)
                __dslp_fill_browse "$__DSLP_T_NAME" "$DSLP_HOME/archive" || return 1
                ;;
            inbox)
                __dslp_fill_browse "$__DSLP_T_NAME" "$DSLP_HOME/inbox" || return 1
                ;;
            *)
                __dslp_fill_text "$__DSLP_T_NAME" "$__DSLP_T_DEFAULT" || return 1
                ;;
        esac
        cache[$raw]=$__DSLP_FILLED
        if [ "$persistent" = 1 ]; then
            __DSLP_TOPCACHE[$raw]=$__DSLP_FILLED
        fi
    done

    while IFS= read -r line; do
        for raw in "${order[@]}"; do
            line=${line//"{{${raw}}}"/"${cache[$raw]}"}
        done
        __DSLP_ACC+="$line"$'\n'
    done <<< "${content%$'\n'}"
}

# Walks the template: stretches of plain lines go through the persistent top
# cache, loop blocks append one per-answers-filled copy per "y" answer.
#
# The content is split into an array up front — a `while read` over it would
# park stdin on the here-string and every interactive prompt downstream would
# read template lines instead of the user.
__dslp_tpl_expand() {
    local content=$1
    local -a lines=() buf=()
    local i=0 line title body ans

    mapfile -t lines < <(printf '%s\n' "${content%$'\n'}")

    while [ "$i" -lt "${#lines[@]}" ]; do
        line=${lines[$i]}
        i=$((i + 1))

        if [[ $line =~ ^[[:space:]]*\{\{loop[[:space:]]+([^{}|:]+)\}\}[[:space:]]*$ ]]; then
            if [ "${#buf[@]}" -gt 0 ]; then
                __dslp_tpl_fill_segment "$(printf '%s\n' "${buf[@]}")" 1 || return 1
                buf=()
            fi
            title=${BASH_REMATCH[1]}
            __dslp_trim title
            body=''
            while [ "$i" -lt "${#lines[@]}" ]; do
                [[ ${lines[$i]} =~ ^[[:space:]]*\{\{endloop\}\}[[:space:]]*$ ]] && { i=$((i + 1)); break; }
                body+="${lines[$i]}"$'\n'
                i=$((i + 1))
            done
            while :; do
                __dslp_read_line "add a row to \"$title\"? [y/N] " ans || return 1
                case $ans in
                    [yY] | [yY][eE][sS]) ;;
                    *) break ;;
                esac
                __dslp_tpl_fill_segment "$body" || return 1
            done
            continue
        fi
        buf+=("$line")
    done

    if [ "${#buf[@]}" -gt 0 ]; then
        __dslp_tpl_fill_segment "$(printf '%s\n' "${buf[@]}")" 1 || return 1
    fi
}

# __dslp_render <template> <dest>
# Templates without {{ are copied untouched; the built-in fallback content never
# contains any, so ensure/reset/contest only pay the question cost when a seeded
# template really uses placeholders.
__dslp_render() {
    local src=$1 dest=$2
    local content name rendered

    content=$(cat -- "$src" && printf x) || return 1
    content=${content%x}

    case $content in
        *'{{'*) ;;
        *)
            cp -- "$src" "$dest"
            return $?
            ;;
    esac

    __dslp_tpl_validate "$content" || return 1

    __DSLP_SLOT_QUEUE=()
    while IFS= read -r name; do
        [ -n "$name" ] && __DSLP_SLOT_QUEUE+=("$name")
    done < <(__dslp_slot_names)
    __DSLP_SLOT_NEXT=''
    if [ "${#__DSLP_SLOT_QUEUE[@]}" -gt 0 ]; then
        __DSLP_SLOT_NEXT=${__DSLP_SLOT_QUEUE[0]}
    fi
    __DSLP_ACC=''
    declare -gA __DSLP_TOPCACHE=()
    __DSLP_TOPCACHE=()

    # One subshell for the whole question session only: its exit status carries
    # cancellation, while every fill inside it shares the default and the cache.
    __dslp_tpl_expand "$content" && rendered=$__DSLP_ACC || return 1

    printf '%s' "$rendered" > "$dest"
}
