# Per-machine role catalogue.
#
# Keys are `scutil --get LocalHostName` lowercased; bin/hm exports the detected
# hostname as DARWIN_HOST, which flake.nix reads (impure) to pick the entry.
# A hostname without an entry gets no roles, so unlisted machines stay plain.
{
  "christians-mac-mini" = {
    roles = ["inference"];
  };

  # example: a machine that only runs the normal desktop config
  "christians-mbp16" = {
    roles = [];
    # Reach the mac-mini's Rex server through an ssh -L forward of its socket.
    # The label names the host in Rex, so `rex -S mini session ls` works.
    rex.sshForward = {
      label = "mini";
      host = "christians-mac-mini.tail.kemper.wtf";
    };
  };
}
