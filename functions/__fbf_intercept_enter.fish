function __fbf_intercept_enter --description 'Pre-execution Enter handler to detect Bash syntax'
    if commandline --paging-mode; or commandline --search-mode
        commandline -f execute
        return
    end

    set -l cmd (commandline | string collect)
    # Strip trailing newline added by string collect if any
    set cmd (string replace -r '\n$' '' -- "$cmd")

    if __fbf_is_bash_syntax "$cmd"
        echo ""
        __fbf_prompt_user "$cmd"
        set -l prompt_status $status
        if test $prompt_status -ne 2
            commandline ""
        end
        commandline -f repaint
        return
    end

    commandline -f execute
end
