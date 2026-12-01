set -gx LANG C.UTF-8
set -gx LC_ALL C.UTF-8

set -gx EDITOR hx
set -gx GOBIN $HOME/.local/bin

# Set up path
fish_add_path /usr/local/bin
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.local/bin/scripts
fish_add_path $HOME/.cargo/bin
fish_add_path $HOME/go/bin
if test -d /usr/local/go
    fish_add_path /usr/local/go/bin
end
if test -d $HOME/.docker/bin
    fish_add_path $HOME/.docker/bin
end
# Homebrew openjdk is keg-only; put it ahead of the /usr/bin/java stub
if test -d /opt/homebrew/opt/openjdk/bin
    fish_add_path /opt/homebrew/opt/openjdk/bin
end
if test -d $HOME/.pyenv
    pyenv init - | source
end

# Pyenv
set -gx PYENV_ROOT $HOME/.pyenv
fish_add_path $PYENV_ROOT/bin

# Bun
set -gx BUN_INSTALL $HOME/.bun
fish_add_path $BUN_INSTALL/bin

# ripgrep config
set -gx RIPGREP_CONFIG_PATH $HOME/.config/ripgrep/ripgreprc
set -gx TODO_CONFIG $HOME/.config/todo/config

# Use the password manager's SSH agent if this machine has one, so no key is
# on disk: 1Password (work Mac, ~/.1password/agent.sock is a symlink to the
# real socket) or Bitwarden (personal Mac). On other machines, keep
# SSH_AUTH_SOCK as it is.
for sock in $HOME/.1password/agent.sock $HOME/.bitwarden-ssh-agent.sock
    if test -S $sock
        set -gx SSH_AUTH_SOCK $sock
        break
    end
end

# On a remote host, ~/.ssh/rc keeps this link pointed at a live forwarded
# agent. Use it, so that shells in tmux and rex can use the agent too.
set -l forwarded_agent $HOME/.ssh/agent-(hostname).sock
if test -L $forwarded_agent
    set -gx SSH_AUTH_SOCK $forwarded_agent
end

# Use ripgrep for fzf
set -gx FZF_DEFAULT_COMMAND rg --files

if not set -q GITHUB_TOKEN
    if command -q gh
        if set -q TMUX
            echo "GITHUB_TOKEN is unset; setting it with 'gh auth token'."
            echo "To avoid this on every new shell, consider running:"
            echo "  tmux set-environment -g GITHUB_TOKEN (gh auth token)"
            echo "  set -gx GITHUB_TOKEN (gh auth token)"
        end
        set -gx GITHUB_TOKEN (gh auth token 2>/dev/null)
    end
end

if status --is-interactive
    function tmux --wraps tmux
        command tmux -u $argv
    end

    if test -f /opt/homebrew/bin/brew
        # Source the homebrew goodies to get my path set up
        /opt/homebrew/bin/brew shellenv | source
    end

    if command -q fzf
        fzf --fish | source
    end

    # Atuin replaces the fzf ctrl+r history search. Install atuin by hand only
    # on machines that sync history with it.
    if command -q atuin
        atuin init fish --disable-ai | source
    end

    # Use vi key bindings instead of those disgusting emacs bindings.
    # Only with a terminal: they print cursor escapes, which break tools that
    # parse `fish -ilc` output (OpenResearch remote probe).
    if isatty stdout
        fish_vi_key_bindings
    end

    # Set cursors to be more vim-like
    set -gx fish_cursor_default block
    set -gx fish_cursor_insert line
    set -gx fish_cursor_replace_one underscore
    set -gx fish_cursor_visual line
    # Force fish to adjust cursor shape in tmux
    set -g fish_vi_force_cursor 1

    set fish_greeting ''
end

if test -d $HOME/.lmstudio/bin
    fish_add_path --append $HOME/.lmstudio/bin
end
