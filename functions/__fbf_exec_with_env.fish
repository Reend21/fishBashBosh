function __fbf_exec_with_env --description 'Execute command in Bash and sync exported env vars and pwd back to Fish'
    set -l cmd "$argv[1]"

    if test -z "$cmd"
        return 0
    end

    # Optional delegate if user explicitly prefers bass and it is installed
    if set -q FBF_USE_BASS; and test "$FBF_USE_BASS" = "true"; and type -q bass
        bass "$cmd"
        return $status
    end

    set -l pre_env_file (mktemp /tmp/.fbf_pre_env_XXXXXX)
    set -l post_env_file (mktemp /tmp/.fbf_post_env_XXXXXX)
    set -l pwd_file (mktemp /tmp/.fbf_pwd_XXXXXX)

    env -0 > "$pre_env_file"

    set -l bash_script '
__fbf_pwd_file="$2"
__fbf_env_file="$3"
trap '\''pwd > "$__fbf_pwd_file"; env -0 > "$__fbf_env_file"'\'' EXIT
eval "$1"
'
    bash -c "$bash_script" _ "$cmd" "$pwd_file" "$post_env_file"
    set -l bash_exit $status

    # Parse pre and post null-delimited env snapshots
    set -l pre_entries (string split0 < "$pre_env_file")
    set -l post_entries (string split0 < "$post_env_file")

    # Collect pre-existing keys for unset detection
    set -l pre_keys
    for entry in $pre_entries
        if test -z "$entry"
            continue
        end
        set -l kv (string split -m 1 '=' -- "$entry")
        if test (count $kv) -eq 2
            set -a pre_keys $kv[1]
        end
    end

    set -l post_keys
    for entry in $post_entries
        if test -z "$entry"
            continue
        end
        set -l kv (string split -m 1 '=' -- "$entry")
        if test (count $kv) -ne 2
            continue
        end

        set -l key $kv[1]
        set -l val $kv[2]
        set -a post_keys $key

        # Filter out read-only / shell-internal variables
        if string match -qr '^(?:PWD|OLDPWD|SHLVL|_|BASH_.*|RANDOM|LINENO|SECONDS|PPID|UID|EUID|GROUPS|HISTCMD|IFS|OPTIND|OPTERR)$' -- "$key"
            continue
        end

        # Skip unchanged entries
        if contains -- "$entry" $pre_entries
            continue
        end

        set -gx $key "$val"
    end

    # Handle variables unset in Bash
    for key in $pre_keys
        if string match -qr '^(?:PWD|OLDPWD|SHLVL|_|BASH_.*|RANDOM|LINENO|SECONDS|PPID|UID|EUID|GROUPS|HISTCMD|IFS|OPTIND|OPTERR)$' -- "$key"
            continue
        end
        if not contains -- "$key" $post_keys
            set -e $key
        end
    end

    # Sync working directory if changed
    if test -s "$pwd_file"
        set -l new_pwd (string trim -r -c \n < "$pwd_file")
        if test -n "$new_pwd"; and test "$new_pwd" != "$PWD"; and test -d "$new_pwd"
            builtin cd -- "$new_pwd"
        end
    end

    # Clean up temporary snapshot files
    rm -f "$pre_env_file" "$post_env_file" "$pwd_file"

    return $bash_exit
end
