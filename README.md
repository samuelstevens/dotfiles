# Dotfiles

Dotfiles are symlinked with GNU Stow (`stow-all.py`), and CLI tools are managed declaratively with **Nix + Home Manager** (`home-manager/.config/home-manager/`).

## Fresh Machine Setup

### 1. Install Nix
* **macOS:** Install [Determinate Nix](https://determinate.systems/) (or Lix). Requires `sudo` once at install time; day-to-day usage is rootless.
* **Linux without `sudo` (e.g., `amdcluster`):** Use `nix-user-chroot` (requires unprivileged user namespaces) or `nix-portable` to bind-mount `~/.nix` at `/nix`.

### 2. Clone & Stow Dotfiles

```sh
git clone https://github.com/samuelstevens/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
uv run stow-all.py
```

Preview or list stow packages first:

```sh
uv run stow-all.py --list
uv run stow-all.py --dry-run
```

### 3. Activate Home Manager

```sh
nix run home-manager -- switch
```

Home Manager reads `~/.config/home-manager/flake.nix` and auto-selects the configuration matching `$USER` (or `$USER@$HOSTNAME`). On macOS, also add `~/.nix-profile/bin/fish` to `/etc/shells` and switch your login shell:

```sh
echo "$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
chsh -s "$HOME/.nix-profile/bin/fish"
```

### 4. Updating Tools

Run `update-tools` from any directory to update the Nix flake, `nvfetcher` binary sources, Home Manager, `uv` tools, and Homebrew (macOS GUI casks).

---

## Migrating an Existing Machine from `ghrel` / `uv-tools` to Nix

Use this checklist when updating an older machine (other Macs or `amdcluster`) that still has `ghrel`, `uv-tools`, or manual `~/.local/bin` builds:

1. **Install Nix** (Determinate Nix on macOS, or `nix-user-chroot` on Linux without `sudo`).
2. **Pull dotfiles and restow:**
   ```sh
   cd ~/.dotfiles
   git pull
   uv run stow-all.py home-manager fish kitty tmux helix
   ```
   Make sure `~/.config/home-manager` is a single directory symlink (`ls -ld ~/.config/home-manager`), not individual file symlinks.
3. **Activate Home Manager before removing old binaries:**
   ```sh
   nix run home-manager -- switch
   ```
   Open a new `fish` shell (`exec fish`) and confirm `~/.nix-profile/bin` is on `$PATH`.
4. **Switch your login shell off `~/.local/bin/fish`:**
   * macOS: add `$HOME/.nix-profile/bin/fish` to `/etc/shells` and run `chsh -s "$HOME/.nix-profile/bin/fish"`.
   * Linux (`amdcluster`): update your login profile / wrapper to launch `~/.nix-profile/bin/fish` inside `nix-user-chroot`.
5. **Remove `ghrel` and old shadowed binaries:**
   * Because `config.fish` puts `~/.local/bin` ahead of `~/.nix-profile/bin`, any leftover binaries in `~/.local/bin` will shadow Nix until deleted.
   * Run `ghrel prune` (if `ghrel` is still installed), then remove:
     ```sh
     rm -rf ~/.local/share/ghrel ~/.config/ghrel
     rm -f ~/.local/bin/{hx,uv,uvx}
     rm -rf ~/.dotfiles/helix/.config/helix/runtime
     ```
6. **Uninstall migrated `uv` tools:**
   ```sh
   uv tool uninstall ghrel ast-grep-cli ruff ty
   rm -f ~/.config/uv/tools.txt ~/.config/fish/functions/uv-tools.fish
   ```
7. **Verify in a fresh `fish` shell:**
   ```fish
   for cmd in fish hx rg fd uv ruff ty codex pi bx
       printf "%-10s %s\n" $cmd (command -v $cmd)
   end
   ```
   Every command should resolve to `~/.nix-profile/bin/...`.
