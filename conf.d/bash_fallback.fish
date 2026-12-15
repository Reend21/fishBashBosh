# fish-bash-fallback: Interactive Bash fallback plugin for Fish Shell
# Compatible with Fisher and system-wide vendor_conf.d installation.

# Universal auto-run toggle (default: false)
if not set -q FBF_AUTO_RUN
    set -U FBF_AUTO_RUN false 2>/dev/null; or set -g FBF_AUTO_RUN false
end

function fbf_reset --description 'Reset fish-bash-fallback auto-run mode to interactive prompt'
    set -e -g FBF_AUTO_RUN 2>/dev/null
    set -U FBF_AUTO_RUN false 2>/dev/null; or set -g FBF_AUTO_RUN false
    echo "[fish-bash-fallback] Auto-run disabled. Interactive prompt restored."
end

function __fbf_bind_keys --description 'Bind Enter keys safely for default and vi keybindings'
    bind \r __fbf_intercept_enter 2>/dev/null
    bind \n __fbf_intercept_enter 2>/dev/null
    bind -M insert \r __fbf_intercept_enter 2>/dev/null
    bind -M insert \n __fbf_intercept_enter 2>/dev/null
end

function __fbf_on_key_bindings --on-variable fish_key_bindings
    if status is-interactive
        __fbf_bind_keys
    end
end

function __fbf_on_postexec --on-event fish_postexec
    set -l last_status $status
    __fbf_postexec_check $last_status "$argv[1]"
end

if status is-interactive
    __fbf_bind_keys
end
