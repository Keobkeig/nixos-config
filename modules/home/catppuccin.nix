# Catppuccin Macchiato for bat and btop, on hosts without Stylix (the
# workstation's Stylix themes both itself).
{ inputs, ... }:

{
  flake.modules.homeManager.catppuccin = {
    programs.bat = {
      config.theme = "Catppuccin Macchiato";
      themes."Catppuccin Macchiato" = {
        src = inputs.catppuccin-bat;
        file = "themes/Catppuccin Macchiato.tmTheme";
      };
    };

    programs.btop.settings.color_theme = "catppuccin_macchiato.theme";

    xdg.configFile."btop/themes/catppuccin_macchiato.theme".source =
      "${inputs.catppuccin-btop}/themes/catppuccin_macchiato.theme";
  };
}
