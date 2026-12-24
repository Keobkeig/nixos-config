# VS Code (the app itself comes from the visual-studio-code cask): settings and
# keybindings linked from dotfiles/vscode so edits in VS Code land in the repo,
# and extensions.txt installed on each switch. Refresh the list with:
#   code --list-extensions | sort > ~/nixos-config/dotfiles/vscode/extensions.txt
{
  flake.modules.homeManager.vscode =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dir = "${config.home.homeDirectory}/nixos-config/dotfiles/vscode";
      user =
        if pkgs.stdenv.hostPlatform.isDarwin then
          "Library/Application Support/Code/User"
        else
          ".config/Code/User";
    in
    {
      home.file = lib.genAttrs [ "${user}/settings.json" "${user}/keybindings.json" ] (f: {
        source = config.lib.file.mkOutOfStoreSymlink "${dir}/${baseNameOf f}";
      });

      # Only installs what's missing; never uninstalls.
      home.activation.vscodeExtensions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        code=$(PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" command -v code || true)
        if [ -n "$code" ] && [ -f "${dir}/extensions.txt" ]; then
          have=$("$code" --list-extensions 2>/dev/null | tr 'A-Z' 'a-z')
          while read -r ext; do
            [ -n "$ext" ] || continue
            printf '%s\n' "$have" | grep -qxF "$(printf '%s' "$ext" | tr 'A-Z' 'a-z')" ||
              run "$code" --install-extension "$ext" --force
          done < "${dir}/extensions.txt"
        fi
      '';
    };
}
