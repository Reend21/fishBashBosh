function __fbf_enter_bash_prepopulated --description 'Copy command to clipboard if available and launch interactive Bash with command ready in history'
    set -l cmd "$argv[1]"

    # Copy to system clipboard if available (silently ignored on headless/TTY)
    if set -q WAYLAND_DISPLAY; and type -q wl-copy
        printf '%s' "$cmd" | wl-copy 2>/dev/null
    else if set -q DISPLAY
        if type -q xclip
            printf '%s' "$cmd" | xclip -selection clipboard 2>/dev/null
        else if type -q xsel
            printf '%s' "$cmd" | xsel -b 2>/dev/null
        end
    end

    set -l rcfile (mktemp /tmp/.fbf_bashrc_XXXXXX)
    set -l cmdfile (mktemp /tmp/.fbf_cmd_XXXXXX)
    printf '%s' "$cmd" > "$cmdfile"

    printf '%s\n' \
        '[ -f ~/.bashrc ] && . ~/.bashrc' \
        "__fbf_cmd=\$(cat '$cmdfile')" \
        "rm -f '$cmdfile' '$rcfile'" \
        'if [ -n "$__fbf_cmd" ]; then' \
        '    history -s -- "$__fbf_cmd"' \
        '    __fbf_inject_cmd() { READLINE_LINE="$__fbf_cmd"; READLINE_POINT=${#READLINE_LINE}; }' \
        '    bind -x '\''"\C-x\C-f": __fbf_inject_cmd'\'' 2>/dev/null' \
        '    printf "\033[2m[fish-bash-fallback] Command copied & added to Bash history (press ↑ or Ctrl+X Ctrl+F to recall).\033[0m\n"' \
        'fi' > "$rcfile"

    bash --rcfile "$rcfile" -i
end
