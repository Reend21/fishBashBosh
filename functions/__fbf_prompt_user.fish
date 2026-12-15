function __fbf_prompt_user --description 'Interactive 3-option prompt for Bash fallback'
    set -l cmd "$argv[1]"

    if test -z "$cmd"
        return 0
    end

    # Auto-run mode: skip prompt and execute directly in Bash
    if set -q FBF_AUTO_RUN; and test "$FBF_AUTO_RUN" = "true"
        set_color --dim
        echo "[fish-bash-fallback] Running in Bash..."
        set_color normal
        __fbf_exec_with_env "$cmd"
        set -l rc $status
        builtin history append -- "$cmd" 2>/dev/null
        return $rc
    end

    echo 'Hmm, bu betik "BASH" ortamında çalıştırılmak üzere yazılmış gibi.. BASH'\''e geçilsin mi?'
    echo '  [1] Evet, bu komudu bash te çalıştır (Her zaman bunu otomatik yapmak için [A])'
    echo '  [2] Beni bash oturumuna sok (son çalıştırılan betik kopyalanmış halde)'
    echo '  [3] Hayır, boşver (betiği veya eklentiyi çalıştırmadan çık)'

    set -l choice ""
    read -n 1 -P 'Seçiminiz [1/A/2/3] (Varsayılan: 1): ' choice
    set -l read_status $status
    echo ""

    # Ctrl+C or EOF or Esc -> cancel cleanly
    if test $read_status -ne 0; or test "$choice" = (printf '\e')
        return 2
    end

    switch "$choice"
        case '' '1'
            __fbf_exec_with_env "$cmd"
            set -l rc $status
            builtin history append -- "$cmd" 2>/dev/null
            return $rc
        case 'a' 'A'
            set -U FBF_AUTO_RUN true 2>/dev/null; or set -g FBF_AUTO_RUN true
            set_color --dim
            echo "[fish-bash-fallback] Auto-run enabled (run 'fbf_reset' to restore prompt). Running in Bash..."
            set_color normal
            __fbf_exec_with_env "$cmd"
            set -l rc $status
            builtin history append -- "$cmd" 2>/dev/null
            return $rc
        case '2'
            __fbf_enter_bash_prepopulated "$cmd"
            return $status
        case '3'
            return 2
        case '*'
            return 2
    end
end
