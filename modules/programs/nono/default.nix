{pkgs, ...}: {
  home.packages = [pkgs.nono];
  # nono resolves user profiles from $XDG_CONFIG_HOME/nono/profiles
  xdg.configFile."nono/profiles/permissive.json".source = ./permissive.json;
}
