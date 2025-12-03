{
  description = "Advent of Code (rs)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            # Project requirements
            ## Rust
            rustc
            rustup
            rustfmt
            rust-analyzer
            cargo
            cargo-lambda
            clippy

            # SCM
            git
            gnupg   # To sign commits
            openssh # Connect to git over ssh
            openssl # Certs 'n things

            # Developer preferences
            eza     # Add color to LS
            ripgrep # grep but don't check hidden dirs
            fzf     # fuzzy text search
            just    # Task runner
            fd      # hella fast find for use with nvim telescope
            tree-sitter # to use with nvim when files not seen before

            # common cli utils
            jq
            wget
            curl
            less
            unzip
            bash-completion

            #Vim
            vim
            vimPlugins.ale
            vimPlugins.vim-lsp-ale

            #NeoVim
            neovim
            vimPlugins.nvim-lspconfig
            vimPlugins.lazy-nvim
            vimPlugins.trouble-nvim
            vimPlugins.mason-nvim
            vimPlugins.mason-lspconfig-nvim
            vimPlugins.nvim-fzf
            vimPlugins.null-ls-nvim
            vimPlugins.nvim-treesitter
            vimPlugins.nvim-treesitter-context
            vimPlugins.nvim-treesitter-parsers.just
            vimPlugins.nvim-treesitter-parsers.jsonc
            vimPlugins.nvim-treesitter-parsers.json
            vimPlugins.nvim-treesitter-parsers.rust
          ];

          # Environment variables
          EDITOR="vim";
          RUST_SRC_PATH="${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";

          shellHook = ''
            alias ls="eza --icons"
            alias make=just

            # to type password for signing commits
            export GPG_TTY=$(tty)

            # This enables bash completion
            source ${pkgs.bash-completion}/etc/profile.d/bash_completion.sh

            parse_git_branch() {
              git rev-parse --is-inside-work-tree &>/dev/null || return
              branch=$(git symbolic-ref --short HEAD 2>/dev/null)
              status=$(git status --porcelain 2>/dev/null)
              dirty=""
              [[ -n "$status" ]] && dirty="*"
              echo "($branch$dirty)"
            }

            PS1="\t (\[\e[1;31m\]jobs:\j\e[0m) \
            \[\e[38;5;160m\]$(if [[ $? != 0 ]]; then echo "✘"; fi)\[\e[0m\] \
            \[\e[38;5;33m\]\w\[\e[0m\] \
            \[\e[38;5;178m\]$(parse_git_branch)\[\e[0m\]\n\$ "
          '';
        };
      });
}
