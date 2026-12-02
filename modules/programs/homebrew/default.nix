{
  pkgs,
  lib,
  ...
}: let
  taps = [
    "charmbracelet/tap"
    "protonpass/tap"
  ];

  casks = [
    "1password"
    "claude-code"
    "ghostty"
    "ollama-app"
    "proton-drive"
    "proton-pass"
    "protonvpn"
    "zen"
  ];

  brews = [
    "charmbracelet/tap/crush"
    "protonpass/tap/pass-cli"
  ];

  brewfile = pkgs.writeText "Brewfile" (
    lib.concatStringsSep "\n" (
      (map (t: ''tap "${t}", trusted: true'') taps)
      ++ (map (c: ''cask "${c}"'') casks)
      ++ (map (b: ''brew "${b}"'') brews)
    )
  );
in {
  home.activation.homebrewBundle = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ -x /opt/homebrew/bin/brew ]; then
      target="$HOME/.cache/homebrew/Brewfile"
      mkdir -p "$(dirname "$target")"
      cp -f ${brewfile} "$target"
      $DRY_RUN_CMD /opt/homebrew/bin/brew bundle --file="$target"
    fi
  '';
}
