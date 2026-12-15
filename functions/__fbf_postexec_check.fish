function __fbf_postexec_check --description 'Runtime postexec detector for Bash builtins that fail in Fish'
    set -l last_status $argv[1]
    set -l cmd "$argv[2]"

    if test -z "$cmd"; or string match -qr '^\s+$' -- "$cmd"
        return 0
    end

    # Respect exclusions: leading space, `command ...`, direct executables, explicit bash/sh
    if string match -qr '^\s+' -- "$cmd"
        return 0
    end
    if string match -qr '^command\s+' -- "$cmd"
        return 0
    end
    if string match -qr '^(?:\./|/|~/|(?:ba)?sh(?:\s|$))' -- "$cmd"
        return 0
    end

    set -l should_prompt 0

    if test "$last_status" -eq 127
        # Bash builtins that may pass Fish syntax check (e.g. `unset FOO`, `export FOO=bar`, `alias a=b`)
        if string match -qr '^(?:export|unset|declare|local|readonly)\s+[A-Za-z_]' -- "$cmd"
            set should_prompt 1
        else if string match -qr '^alias\s+[A-Za-z_][A-Za-z0-9_]*=' -- "$cmd"
            set should_prompt 1
        end
    end

    # `source script.sh` failing in Fish when the target file is valid Bash
    if test $should_prompt -eq 0; and test "$last_status" -ne 0
        set -l m (string match -r '^\s*(?:source|\.)\s+([^\s;|&]+\.sh)\b' -- "$cmd")
        if test (count $m) -ge 2
            set -l target_file $m[2]
            if test -f "$target_file"
                if not fish -n "$target_file" >/dev/null 2>&1; and bash -n "$target_file" >/dev/null 2>&1
                    set should_prompt 1
                end
            end
        end
    end

    if test $should_prompt -eq 1
        __fbf_prompt_user "$cmd"
    end
end
