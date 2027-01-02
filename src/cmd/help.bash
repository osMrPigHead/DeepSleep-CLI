# part: cmd/help — the only user-facing documentation.
__dslp_cmd_help() {
    cat <<'HELP'
dslp — competitive programming workspace manager

A workspace is a directory holding:
  slots/      the problems you are working on right now, hard links into archive/
  inbox/      scratch files that have no slot and no archive home yet
  archive/    everything you have solved, under contests/ practice/ templates/ ...
  templates/  files to seed new files from (default.cpp and inbox.cpp live here)

setup
  dslp init                     create the skeleton here, activate this workspace
  dslp new <dir>                mkdir, cd, init
  dslp deactivate               stop tracking this workspace (files stay)

inbox (scratch files, no slot needed)
  dslp add                      pick a folder in inbox/, name the file, pick a
                                template (cursor starts on inbox.cpp), fill it
  dslp start <slot>             pick a file in inbox/, hard-link <slot>.cpp to it,
                                then offer to run its leading "// dslp:" header
                                commands (only: assign <slot> <archive>)
  dslp done                     pick a file in inbox/ and a folder in archive/,
                                always asked for the archive name (clash makes it
                                required), move it there (inode kept, links survive)
  dslp cancel                   pick a file in inbox/ and delete it

slots (require an active workspace)
  dslp assign <slot>            browse archive/, bind <slot>.cpp to the picked file
  dslp create <slot>            browse archive/, name the file, pick a template
                                (cursor starts on default.cpp), fill it, bind
  dslp save <slot>              hard-link <slot>.cpp into a picked archive folder
  dslp ensure <slot>            create a plain <slot>.cpp from the default template
  dslp reset <slot>             replace <slot>.cpp with a fresh copy of the
                                default template, unbinding it from archive/
  dslp resetall                 reset every slot at once
  dslp remove <slot>            delete <slot>.cpp, leave the archived file alone
  dslp clear                    remove every slot
  dslp contest <count>          new archive/contests/<name>/ with <count> files,
                                rename the generated names in fzf, then bind the slots

template placeholders (filled when a template seeds a file)
  {{name}}                      required text; empty re-asks, ESC cancels
  {{name|default}}              text, empty answer takes the default
  {{name:slot}}                 typed slot name, TAB picks existing slots in fzf;
                                the default follows the previous answer in order
  {{name:archive}}              fzf over archive/, value is archive-relative path
  {{name:inbox}}                fzf over inbox/
  {{loop Title}} ... {{endloop}}repeat the block, one filled copy per "y" answer
HELP
}
