{
  description = "Zmacs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };

    emacs = pkgs.emacs30-pgtk.pkgs.withPackages (epkgs: with epkgs; [
      magit
      meow
      corfu
      popper
      rainbow-delimiters

      dashboard
      kaolin-themes
      marginalia
      olivetti

      org-bullets
      org-appear
      org-roam
      org-download

      # Treesitter
      nix-ts-mode
      # astro-ts-mode
      (treesit-grammars.with-grammars (g: [
	g.tree-sitter-c
	g.tree-sitter-cpp
	g.tree-sitter-python
	g.tree-sitter-rust
	g.tree-sitter-go
	g.tree-sitter-nix
	g.tree-sitter-sql
	g.tree-sitter-javascript
	g.tree-sitter-typescript
	g.tree-sitter-astro
	g.tree-sitter-yaml
	g.tree-sitter-latex
	g.tree-sitter-typst
	g.tree-sitter-scheme
      ]))
    ]);

    zmacs = pkgs.writeShellApplication {
      name = "zmacs";
      runtimeInputs = [
	emacs
	# Fonts
	pkgs.nerd-fonts.jetbrains-mono
	pkgs.nerd-fonts.fira-code
	# LSP
	pkgs.clang-tools
     ];
      text = ''
	exec ${emacs}/bin/emacs --init-directory=${./emacs} "$@"
      '';
    };
  in {
    packages.${system}.default = zmacs;
  };
}
