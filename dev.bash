# Dev entry point: . ./dev.bash   (source it, do not execute it)
#
# Loads src/ in the same order build.sh concatenates it, so editing a fragment and
# re-sourcing is enough — no rebuild needed until you want to test dist/dslp.bash.
# The installed library is untouched, and DSLP_HOME stays wherever it was.

if [ -z "${BASH_SOURCE[0]:-}" ]; then
    printf 'dev: source this file instead of running it\n' >&2
    exit 1
fi

_dev_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P) || return 1

for _part in "$_dev_root/src/preamble.bash" \
    "$_dev_root"/src/lib/*.bash \
    "$_dev_root"/src/cmd/*.bash \
    "$_dev_root/src/main.bash"; do
    if [ ! -f "$_part" ]; then
        printf 'dev: missing fragment %s\n' "$_part" >&2
        continue
    fi
    . "$_part"
done

unset _part
printf 'dev: dslp loaded from %s/src\n' "$_dev_root"
unset _dev_root
