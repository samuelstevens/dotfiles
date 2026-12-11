# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) (`stow-all.py`) and CLI tools managed with [Nix](https://zero-to-nix.com/) + [Home Manager](https://nix-community.github.io/home-manager/).

## New Machine

1. **Install Nix:**
   * **macOS:** [Determinate Nix](https://determinate.systems/) (or [Lix](https://lix.systems/)). Needs `sudo` once; day-to-day usage is rootless.
   * **Linux without `sudo` (e.g. `amdcluster`):** [`nix-user-chroot`](https://github.com/nix-community/nix-user-chroot) or [`nix-portable`](https://github.com/DavHau/nix-portable) (requires unprivileged user namespaces).

2. **Clone and stow:**
   ```sh
   git clone https://github.com/samuelstevens/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   uv run stow-all.py
   ```

3. **Install CLI tools with Home Manager:**
   ```sh
   nix run home-manager -- switch
   ```
   This reads [`home-manager/.config/home-manager/flake.nix`](home-manager/.config/home-manager/flake.nix) and auto-picks the config for `$USER` (or `$USER@$HOSTNAME`).

4. **Set `fish` as your login shell (macOS):**
   ```sh
   echo "$HOME/.nix-profile/bin/fish" | sudo tee -a /etc/shells
   chsh -s "$HOME/.nix-profile/bin/fish"
   ```

## Day-to-Day

* **Add/remove a tool:** edit [`home.nix`](home-manager/.config/home-manager/home.nix) (or [`nvfetcher.toml`](home-manager/.config/home-manager/nvfetcher.toml) for binaries outside `nixpkgs`) and run `home-manager switch`.
* **Update everything:** run `update-tools` (updates the Nix flake, [`nvfetcher`](https://github.com/berberman/nvfetcher), Home Manager, `uv` tools, and Homebrew casks).
* **See what's installed:** `home-manager packages`.

## Non-Nix Tools

A few tools are intentionally managed outside Nix:

* **[`terminal-browser`](https://github.com/zenbu-labs/terminal-browser):** Bundles Electron and a browser runtime; use its official installer.
* **`subagent` & `solvent`:** Actively developed locally — install via `just install` from their checkouts into `~/.local/bin/`.
* **macOS GUI apps:** Managed via [Homebrew](https://brew.sh/) casks (`brew install --cask ...`).
* **Niche / internal Python CLIs:** Managed via `uv tool install` (`eval-dashboard-cli`, `modal`, `pybricksdev`).

## Migrating an Existing Machine from `ghrel` to Nix

If an older machine still has `ghrel` and `uv-tools` installed:

1. Install Nix (above), then pull and restow:
   ```sh
   cd ~/.dotfiles && git pull
   uv run stow-all.py home-manager fish kitty tmux helix
   ```
2. Activate Home Manager *before* deleting old binaries, then reload `fish`:
   ```sh
   nix run home-manager -- switch
   exec fish
   ```
3. Switch your login shell from `~/.local/bin/fish` to `~/.nix-profile/bin/fish` (see step 4 above).
4. Clean up old binaries in `~/.local/bin` (which otherwise shadow Nix):
   ```sh
   ghrel prune
   rm -rf ~/.local/share/ghrel ~/.config/ghrel ~/.dotfiles/helix/.config/helix/runtime
   rm -f ~/.local/bin/{hx,uv,uvx}
   uv tool uninstall ghrel ast-grep-cli ruff ty
   rm -f ~/.config/uv/tools.txt ~/.config/fish/functions/uv-tools.fish
   ```
5. Open a new shell and sanity-check `command -v fish hx rg fd uv`.
