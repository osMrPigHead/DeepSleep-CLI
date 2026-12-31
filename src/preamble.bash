# dslp — competitive programming workspace manager.
# part: preamble — no dependencies.
#
# `build.sh` concatenates src/preamble.bash, src/lib/*.bash, src/cmd/*.bash and
# src/main.bash into dist/dslp.bash, the single file your shell profile sources.
# A fragment is not meant to be sourced on its own; use dev.bash while hacking.
#
# DSLP_HOME is the absolute path of the active workspace root. `dslp init` and
# `dslp new` set it, `dslp deactivate` clears it, and it lives only in the shell
# where it was set — that is what makes `dslp` a sourced function instead of an
# executable: a subprocess could not change our directory, environment or prompt.

__DSLP_VERSION='0.1.0'
