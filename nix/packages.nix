pkgs:

# Add each tool of this project here. Pin the same tool in .config/mise.toml.
[
  pkgs.actionlint
  pkgs.copier
  pkgs.deadnix
  pkgs.git
  pkgs.gitleaks
  pkgs.just
  pkgs.just-lsp
  (pkgs.callPackage ./pkgs/just-shellcheck.nix { })
  pkgs.lychee
  pkgs.nixfmt
  pkgs.pinact
  pkgs.prek
  pkgs.python3
  pkgs.reuse
  pkgs.rumdl
  pkgs.shellcheck
  pkgs.statix
  pkgs.typos
  pkgs.uv
  pkgs.yamllint
  pkgs.zizmor
  (pkgs.callPackage ./pkgs/specscore.nix { })
  pkgs.beads
  pkgs.knope
  pkgs.typst
  pkgs.typstyle
  pkgs.tinymist
  pkgs.git-cliff
  pkgs.gh
  pkgs.file
]
++ pkgs.lib.optional (pkgs.stdenv.hostPlatform.system == "x86_64-linux") (
  pkgs.callPackage ./pkgs/tytanic.nix { }
)
