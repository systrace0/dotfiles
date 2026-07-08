#!/bin/zsh

# Source Homebrew environment for Apple Silicon
if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Each Ghostty tab gets its own tmux session (ghostty-1, ghostty-2, ...).
n=1
while tmux has-session -t "ghostty-$n" 2>/dev/null; do
    n=$((n + 1))
done

tmux new-session -s "ghostty-$n"
