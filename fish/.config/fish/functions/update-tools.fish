function update-tools --description "Update Nix/Home Manager, nvfetcher, uv tools, and Homebrew"
    set -l hm_dir "$HOME/.config/home-manager"

    if test -d "$hm_dir"
        echo "==> Updating Nix flake"
        nix flake update --flake "$hm_dir"
        or return

        if test -f "$hm_dir/nvfetcher.toml"; and command -q nvfetcher
            echo "==> Updating nvfetcher sources"
            set -l tmpkey ""
            set -l nvf_args -c "$hm_dir/nvfetcher.toml" -o "$hm_dir/_sources"
            if command -q gh
                set -l token (gh auth token 2>/dev/null)
                if test -n "$token"
                    set tmpkey (mktemp)
                    printf '[keys]\ngithub = "%s"\n' "$token" > "$tmpkey"
                    set -a nvf_args -k "$tmpkey"
                end
            end
            nvfetcher $nvf_args
            set -l nvf_status $status
            if test -n "$tmpkey"
                rm -f "$tmpkey"
            end
            test $nvf_status -eq 0
            or return $nvf_status
        end

        echo "==> Switching Home Manager"
        home-manager switch
        or return
    end

    if command -q uv
        echo "==> Upgrading uv tools"
        uv tool upgrade --all
        or return
    end

    if command -q brew
        echo "==> Upgrading Homebrew"
        brew upgrade
        or return
    end
end
