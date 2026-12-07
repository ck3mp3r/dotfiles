# Per-machine role catalogue.
#
# Keys are `scutil --get LocalHostName` lowercased; bin/hm exports the detected
# hostname as DARWIN_HOST, which flake.nix reads (impure) to pick the entry.
# A hostname without an entry gets no roles, so unlisted machines stay plain.
{
  "christians-mac-mini" = {
    roles = ["inference"];
    # omlx guard ceiling. Soft watermark is 0.9x this value, hard watermark 0.97x
    # (52.2GB / 56.3GB at 58). Qwen4-35B-A3B costs ~32.7GiB resident plus
    # ~23.3kB of KV per token, so a 1M-token conversation needs ~54GiB before
    # prefill transients; below 58 the guard aborts it. The Metal wired limit in
    # modules/darwin.nix has to allow the same number, otherwise min() clamps it
    # back to Apple's 51.8GiB default.
    omlx = {
      guardCeilingGb = 58;
    };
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
