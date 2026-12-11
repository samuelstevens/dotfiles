{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  custom = import ./packages.nix { inherit pkgs; };
in
{
  # Don't change this after initial setup.
  home.stateVersion = "25.05";

  # Let Home Manager install and manage the `home-manager` CLI itself.
  programs.home-manager.enable = true;
  news.display = "silent";

  # Packages-only for now; keep using `stow-all.py` for dotfiles.
  home.packages = with pkgs; [
    # Editor (custom fork from github:samuelstevens/helix)
    # Note: first switch compiles from source once per commit/machine.
    inputs.helix.packages.${system}.default

    # Shell & terminal
    fish
    tmux
    fzf
    stow

    # Core CLI tools (formerly ghrel / brew)
    ripgrep
    fd
    sd
    difftastic
    lazygit
    jujutsu
    gh
    git
    just
    hyperfine
    shellcheck
    dua
    diskus
    s5cmd
    lychee
    tokei
    entr
    htop
    wget
    pandoc
    poppler-utils
    exercism
    xan
    tre-command
    pipe-rename

    # Coding agents
    pi-coding-agent

    # Build & language toolchains
    uv
    fnm
    ruff
    ast-grep
    ty
    golangci-lint
    typescript
    tailwindcss
    copilot-language-server
    ffmpeg
    roc
    gren
    nvfetcher

    # Custom packages not in nixpkgs (defined in ./packages.nix, updated via nvfetcher)
    custom.bx
    custom.codex
    custom.codex-code-mode-host
    custom.parqeye
    custom.usr-tmpfiles
    custom.gren-format
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    custom.pbcopy
  ];
}
