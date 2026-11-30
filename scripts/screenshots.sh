#!/bin/bash
# Regenerates the README screenshots in docs/images/<lang>/ from the real app window.
# Each language runs in a private home folder with a generated demo project and a plain zsh prompt,
# so no real workspace, session, shell configuration or terminal record is touched.
# Needs Screen Recording permission for the terminal app running it.
set -euo pipefail
cd "$(dirname "$0")/.."
for lang in en zh-Hans; do
    d=$(mktemp -d "${TMPDIR:-/tmp}/feather-shots.XXXXXX")
    trap 'rm -rf -- "$d"' EXIT
    printf "PROMPT='%%F{39}demo-project%%f %%F{76}❯%%f '\nunsetopt PROMPT_SP\n" > "$d/.zshrc"
    : > "$d/.zprofile"
    env -u TERM_PROGRAM CFFIXED_USER_HOME="$d" FEATHERVIEW_TERMINAL_PIDS_DIR="$d/pids" ZDOTDIR="$d" SHELL=/bin/zsh \
        ./build/screenshots "$lang" "docs/images/$lang"
    rm -rf -- "$d"
    trap - EXIT
done
