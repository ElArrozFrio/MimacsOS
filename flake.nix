{
  description = "Zmacs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };

    emacs = pkgs.emacs30-pgtk.pkgs.withPackages (epkgs: with epkgs; [
      # Text Editing/Navigation #
      meow flash lispy

      # Tools
      magit hl-todo rainbow-delimiters

      # Minibuffer Completion #
      corfu marginalia

      # Layout
      olivetti

      ### ORG MODE ###
      # Appearance
      org-modern org-appear
      #
      org-roam # Zettelkasten Note
      org-download
      # gnosis

      # Email
      # mu4e

      # Themes
      # base16-theme
      kaolin-themes

      # Software Development #
      dap-mode # TODO: setup configuration

      nix-ts-mode

      # Treesitter
      (treesit-grammars.with-grammars (g: [
        g.tree-sitter-c
        g.tree-sitter-cpp
        g.tree-sitter-python
        g.tree-sitter-rust
        g.tree-sitter-go
        g.tree-sitter-nix
        g.tree-sitter-sql
        g.tree-sitter-javascript
        # g.tree-sitter-typescript
        g.tree-sitter-astro
        g.tree-sitter-yaml
        g.tree-sitter-latex
        g.tree-sitter-typst
        g.tree-sitter-scheme
      ]))

      ### Custom Packages ###
      # org-mode srs
      # (callPackage ./pkgs/org-fc.nix {})

      # AI
    ]);

    zmacs = pkgs.writeShellApplication {
      name = "zmacs";
      runtimeInputs = [
        emacs
        # Fonts
        pkgs.roboto
        pkgs.nerd-fonts.fira-code
        pkgs.nerd-fonts.jetbrains-mono

        # LSP
        pkgs.clang-tools

        # Extras
        # pkgs.fswatch # File change monitor. Used for Vulpea node sync

        pkgs.zoxide # TODO: integrate with completing-read

        # pkgs.gawk # org-fc dependency
        # pkgs.findutils # org-fc dependency
      ];
      text = ''
        exec ${emacs}/bin/emacs --init-directory=${./emacs} "$@"
      '';
    };
  in {packages.${system}.default = zmacs;};
}
