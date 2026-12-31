# part: cmd/help — the only user-facing documentation.
__dslp_cmd_help() {
    cat <<'HELP'
dslp — competitive programming workspace manager

A workspace is a directory holding:
  slots/      the problems you are working on right now, as links into archive/
  archive/    everything you have solved, under contests/ practice/ templates/ ...
  templates/  files to seed new archive entries from (default.cpp lives here)

setup
  dslp init                     create the skeleton here, activate this workspace
  dslp new <dir>                mkdir, cd, init
  dslp deactivate               stop tracking this workspace (files stay)

slots (require an active workspace)
  dslp assign <name>            browse archive/, bind <name>.cpp to the picked file
  dslp create <name>            browse archive/, name the file, pick a template,
                                bind <name>.cpp to what was created
  dslp ensure <name>            create an unbound <name>.cpp from the default template
  dslp release <name>           unbind <name>.cpp, refill it from templates/default.cpp
  dslp release-all              release every bound slot at once
  dslp remove <name>            delete <name>.cpp, leave the archived file alone
  dslp clean                    remove every slot
  dslp contest <count>          new archive/contests/<name>/ with <count> files,
                                rename the generated names in fzf, then bind the slots
  dslp list                     show each slot and the archive path it is bound to
HELP
}
