# Fishtape test suite for fish-bash-fallback
# Run with: fishtape tests/test_bash_fallback.fish

set -l repo_root (realpath (dirname (status filename))/..)
set -p fish_function_path "$repo_root/functions"
source "$repo_root/conf.d/bash_fallback.fish"

# --- 1. Bash Syntax & Heuristic Detection ---

@test "detects bash for-loop syntax" (
    __fbf_is_bash_syntax 'for i in 1 2 3; do echo $i; done'
) $status -eq 0

@test "detects bash while-loop with here-string" (
    __fbf_is_bash_syntax 'while read -r line; do echo "$line"; done <<< "hi"'
) $status -eq 0

@test "detects bash [[ ... ]] conditional" (
    __fbf_is_bash_syntax 'if [[ -d /tmp ]]; then echo ok; fi'
) $status -eq 0

@test "detects bash declare" (
    __fbf_is_bash_syntax 'declare -A map; map[a]=1; echo ${map[a]}'
) $status -eq 0

@test "detects bash function foo()" (
    __fbf_is_bash_syntax 'function foo() { echo bar; }'
) $status -eq 0

@test "detects multiline bash with quotes and backticks" (
    __fbf_is_bash_syntax "export FBF_ML='a'\nif [[ -n \"\$FBF_ML\" ]]; then\n  echo \`date +%Y\`\nfi"
) $status -eq 0

# --- 2. Exclusions (Must NOT Intercept) ---

@test "ignores valid fish syntax" (
    __fbf_is_bash_syntax 'for i in 1 2 3; echo $i; end'
) $status -eq 1

@test "ignores incomplete fish syntax" (
    __fbf_is_bash_syntax 'if true'
) $status -eq 1

@test "ignores leading space" (
    __fbf_is_bash_syntax ' for i in 1 2; do echo $i; done'
) $status -eq 1

@test "ignores command prefix" (
    __fbf_is_bash_syntax 'command export FOO=bar'
) $status -eq 1

@test "ignores direct ./script.sh invocation" (
    __fbf_is_bash_syntax './script.sh'
) $status -eq 1

@test "ignores direct /path/to/script.sh invocation" (
    __fbf_is_bash_syntax '/usr/local/bin/deploy.sh'
) $status -eq 1

@test "ignores explicit bash script.sh invocation" (
    __fbf_is_bash_syntax 'bash script.sh'
) $status -eq 1

@test "ignores explicit sh script.sh invocation" (
    __fbf_is_bash_syntax 'sh script.sh'
) $status -eq 1

@test "ignores empty input" (
    __fbf_is_bash_syntax '   '
) $status -eq 1

# --- 3. Environment & PWD Synchronization ---

@test "syncs exported variable from bash to fish" (
    set -e FBF_TEST_NEW
    __fbf_exec_with_env 'export FBF_TEST_NEW="hello world"'
    echo $FBF_TEST_NEW
) = "hello world"

@test "syncs modified variable from bash to fish" (
    set -gx FBF_TEST_MOD "before"
    __fbf_exec_with_env 'export FBF_TEST_MOD="after"'
    echo $FBF_TEST_MOD
) = "after"

@test "syncs unset variable from bash to fish" (
    set -gx FBF_TEST_UNSET "present"
    __fbf_exec_with_env 'unset FBF_TEST_UNSET'
    set -q FBF_TEST_UNSET
) $status -eq 1

@test "syncs working directory change from bash to fish" (
    set -l orig_pwd $PWD
    __fbf_exec_with_env 'cd /tmp'
    set -l synced_pwd $PWD
    builtin cd "$orig_pwd"
    echo $synced_pwd
) = "/tmp"

@test "preserves bash exit code" (
    __fbf_exec_with_env 'exit 42'
) $status -eq 42

@test "handles quotes, backticks, and dollar signs safely" (
    set -e FBF_TEST_COMPLEX
    __fbf_exec_with_env 'export FBF_TEST_COMPLEX="a'\''b \"c\" $(echo d) `echo e`"'
    echo $FBF_TEST_COMPLEX
) = "a'b \"c\" d e"

# --- 4. Auto-Run, fbf_reset & Postexec ---

@test "fbf_reset disables FBF_AUTO_RUN" (
    set -g FBF_AUTO_RUN true
    fbf_reset >/dev/null
    echo $FBF_AUTO_RUN
) = "false"

@test "postexec triggers on exit 127 for unset when FBF_AUTO_RUN is true" (
    set -gx FBF_POSTEXEC_VAR "alive"
    set -g FBF_AUTO_RUN true
    __fbf_postexec_check 127 'unset FBF_POSTEXEC_VAR' >/dev/null
    set -l still_set (set -q FBF_POSTEXEC_VAR; echo $status)
    fbf_reset >/dev/null
    echo $still_set
) = "1"
