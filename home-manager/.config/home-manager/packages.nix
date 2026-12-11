{ pkgs }:
let
  system = pkgs.stdenv.hostPlatform.system;
  sources = pkgs.callPackage ./_sources/generated.nix { };

  # Install a prebuilt binary whose URL, version, and hash are managed by nvfetcher.
  mkBinary =
    {
      pname,
      binName ? pname,
      archive ? true,
      flat ? false,
      binPath ? binName,
    }:
    let
      source = sources."${pname}-${system}";
    in
    pkgs.stdenvNoCC.mkDerivation {
      inherit pname;
      inherit (source) version src;

      dontUnpack = !archive;
      sourceRoot = if archive && flat then "." else null;

      installPhase =
        if archive then
          ''
            runHook preInstall
            install -Dm755 ${binPath} $out/bin/${binName}
            runHook postInstall
          ''
        else
          ''
            runHook preInstall
            install -Dm755 $src $out/bin/${binName}
            runHook postInstall
          '';
    };
in
{
  bx = mkBinary {
    pname = "bx";
    archive = false;
  };

  # Codex needs codex-package.json and codex-resources/ next to its real binary path.
  codex =
    let
      source = sources."codex-${system}";
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "codex";
      inherit (source) version src;
      sourceRoot = ".";
      installPhase = ''
        runHook preInstall
        mkdir -p $out/lib/codex $out/bin
        cp -R . $out/lib/codex
        chmod +x $out/lib/codex/bin/codex
        ln -s $out/lib/codex/bin/codex $out/bin/codex
        runHook postInstall
      '';
    };

  codex-code-mode-host = mkBinary {
    pname = "codex-code-mode-host";
    flat = true;
    binPath = "codex-code-mode-host-*";
  };

  parqeye = mkBinary {
    pname = "parqeye";
  };

  # Linux-only: copies to local clipboard over OSC 52 (macOS has native pbcopy).
  pbcopy = mkBinary {
    pname = "pbcopy";
    flat = true;
  };

  usr-tmpfiles = mkBinary {
    pname = "usr-tmpfiles";
    flat = true;
  };

  # Zero-dependency npm package (self-contained Gren-compiled JS script).
  gren-format = pkgs.stdenvNoCC.mkDerivation {
    pname = "gren-format";
    inherit (sources.gren-format) version src;
    buildInputs = [ pkgs.nodejs ];
    installPhase = ''
      runHook preInstall
      install -Dm755 app $out/bin/gren-format
      runHook postInstall
    '';
  };
}
