<p align="center">
  <img width="256" height="256" src="./fishbasbosh.png" />
  <h1 align="center">fishBashBosh</h1>
</p>

Zero-dependency, Fisher-compatible interactive Bash fallback plugin for Fish Shell.

When you paste or type a Bash snippet into an interactive Fish session (such as `for ...; do ...; done`, `[[ ... ]]`, `declare`, `<<<`, `unset VAR`, or `source script.sh`), `fish-bash-fallback` detects it and offers an interactive 3-option prompt to run it in Bash with full environment and working directory synchronization back to Fish.

## Features

- **Zero external dependencies**: Pure Fish + Bash (`env -0` + `string split0` diffing). No Python or `edc/bass` required (optional `FBF_USE_BASS=true` delegation supported).
- **Pre-execution & Runtime detection**:
  - `bind \r` / `\n` (both `default` and `insert` modes for Vi & default keybindings) intercepts commands that fail `fish -n` while passing `bash -n` or matching Bash signatures.
  - `fish_postexec` catches runtime `127` failures on Bash builtins (`unset`, `export`, `alias name=val`, `declare`, `local`, `readonly`) and `source *.sh` with Bash syntax.
- **Safe exclusions**: Never intercepts valid Fish syntax, incomplete Fish blocks, leading-space commands, `command ...`, `./script.sh`, `/path/to/script.sh`, `bash ...`, or `sh ...`.
- **Interactive 3-option prompt**:
  - `[1]` (default / `Enter`): Run in Bash, sync exported/unset variables and `cd` back to Fish, and append to Fish history.
  - `[A]`: Run in Bash and enable `FBF_AUTO_RUN=true` for future detections (reset anytime with `fbf_reset`).
  - `[2]`: Copy command to clipboard (`wl-copy` / `xclip` / `xsel`, if available) and drop into an interactive `bash` session with the command in Bash history (`↑` or `Ctrl+X Ctrl+F` to recall/edit).
  - `[3]` (`Esc` / `Ctrl+C`): Cancel cleanly without executing.

## Installation

### Using [Fisher](https://github.com/jorgebucaran/fisher)

```fish
fisher install <owner>/fish-bash-fallback
```

### System-wide (Linux distribution packaging)

Copy `conf.d/bash_fallback.fish` to `/usr/share/fish/vendor_conf.d/` and `functions/*.fish` to `/usr/share/fish/vendor_functions.d/`:

```sh
sudo install -Dm644 conf.d/bash_fallback.fish /usr/share/fish/vendor_conf.d/bash_fallback.fish
sudo install -Dm644 functions/*.fish -t /usr/share/fish/vendor_functions.d/
```

## Configuration

- `FBF_AUTO_RUN`: Universal variable (`true` / `false`). When `true`, detected Bash commands run automatically in Bash without prompting.
- `fbf_reset`: Helper command to reset `FBF_AUTO_RUN` back to `false`.
- `FBF_USE_BASS`: Set to `true` to delegate execution to `edc/bass` if installed.

## Testing

Run the test suite with [fishtape](https://github.com/jorgebucaran/fishtape):

```fish
fishtape tests/test_bash_fallback.fish
```
