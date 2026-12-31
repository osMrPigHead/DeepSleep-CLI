#!/usr/bin/env bash
# Installs dslp: builds dist/dslp.bash, drops it in ~/.local/share/dslp, and appends
# a marked source block to ~/.bashrc. Safe to re-run — the block is replaced, never
# stacked, and nothing else in the profile is touched.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

bash build.sh

share=$HOME/.local/share/dslp
bin=$HOME/.local/bin
mkdir -p -- "$share" "$bin"
cp -- dist/dslp.bash "$share/dslp.bash"

# dslp has to be a shell function. If it is somehow missing (block not loaded yet,
# a shell that skipped .bashrc), this says so instead of "command not found".
cat > "$bin/dslp" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' \
    'dslp: the shell function is not loaded in this shell.' \
    'dslp: open a new terminal, or run:  . ~/.local/share/dslp/dslp.bash' >&2
exit 127
STUB
chmod +x -- "$bin/dslp"

rc=$HOME/.bashrc
touch -- "$rc"
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
sed '/^# BEGIN dslp$/,/^# END dslp$/d' "$rc" > "$tmp"

# Repeated installs would otherwise leave one more blank line each time.
while [ -s "$tmp" ] && [ -z "$(tail -n 1 "$tmp")" ]; do
    sed -i '$d' "$tmp"
done

# Last, so the block sees the profile's final PS1 before dslp captures it as a base.
cat >> "$tmp" <<'BLOCK'

# BEGIN dslp
if [ -f "$HOME/.local/share/dslp/dslp.bash" ]; then
    . "$HOME/.local/share/dslp/dslp.bash"
fi
# END dslp
BLOCK

cat -- "$tmp" > "$rc"
rm -f -- "$tmp"
trap - EXIT

if ! command -v fzf >/dev/null 2>&1; then
    printf 'install: fzf is not in PATH; assign/create/contest will not work until it is\n' >&2
fi
case ":$PATH:" in
    *":$bin:"*) ;;
    *) printf 'install: note: %s is not in PATH (only the stub lives there)\n' "$bin" >&2 ;;
esac

printf 'installed: %s\nactivate:    open a new shell, or run  . %s/dslp.bash\n' \
    "$share/dslp.bash" "$share"
