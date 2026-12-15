function __fbf_is_bash_syntax --description 'Return 0 if command appears to be Bash syntax and not valid Fish'
    set -l cmd "$argv[1]"

    # Ignore empty or whitespace-only input
    if test -z "$cmd"; or string match -qr '^\s*$' -- "$cmd"
        return 1
    end

    # Exclusions: leading whitespace, `command ...`, direct executables, or explicit bash/sh
    if string match -qr '^\s+' -- "$cmd"
        return 1
    end
    if string match -qr '^command\s+' -- "$cmd"
        return 1
    end
    if string match -qr '^(?:\./|/|~/|(?:ba)?sh(?:\s|$))' -- "$cmd"
        return 1
    end

    # Valid Fish syntax must never be intercepted here
    if printf '%s\n' "$cmd" | fish -n >/dev/null 2>&1
        return 1
    end

    # Passes Bash syntax validation
    if printf '%s\n' "$cmd" | bash -n >/dev/null 2>&1
        return 0
    end

    # Unambiguous Bash signatures (for partial snippets that fail bash -n, e.g. incomplete blocks)
    set -l patterns \
        '(?:^|[;\n|&])\s*export\s+[A-Za-z_][A-Za-z0-9_]*=' \
        '(?:^|[;\n|&])\s*declare\s+' \
        '\[\[.*\]\]' \
        '\$\(' \
        '<<<' \
        '(?:^|[;\n])\s*for\b[^\n]*;\s*do\b' \
        '(?:^|[;\n])\s*while\b[^\n]*;\s*do\b' \
        '(?:^|[;\n])\s*function\s+[A-Za-z_][A-Za-z0-9_]*\s*\(\s*\)'

    for pat in $patterns
        if string match -qr -- "$pat" "$cmd"
            return 0
        end
    end

    return 1
end
