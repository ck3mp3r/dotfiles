{pkgs, ...}: let
  nuMcp = "${pkgs.nu-mcp}/bin/nu-mcp";
  nuMcpTools = "${pkgs.nu-mcp-tools}/share/nushell/mcp-tools";
  replaceMcpPaths = builtins.replaceStrings ["NU_MCP_PATH" "NU_MCP_TOOLS_PATH"] [nuMcp nuMcpTools];
in {
  home.file.".config/nu-agent/config.toml".text =
    replaceMcpPaths (builtins.readFile ./config.toml);

  home.file.".config/nu-agent/agents/researcher.md".source = ./agents/researcher.md;
  home.file.".config/nu-agent/agents/developer.md".source = ./agents/developer.md;
  home.file.".config/nu-agent/agents/orchestrator.md".source = ./agents/orchestrator.md;
  home.file.".config/nu-agent/agents/reviewer.md".source = ./agents/reviewer.md;

  home.file.".config/nu-agent/plugins/terminal-report/mod.nu".source = ./plugins/terminal-report/mod.nu;

  # dev agent
  home.file.".config/nu-agent-dev/config.toml".text =
    replaceMcpPaths (builtins.readFile ./config.dev.toml);

  home.file.".config/nu-agent-dev/agents/researcher.md".source = ./agents/researcher.md;
  home.file.".config/nu-agent-dev/agents/developer.md".source = ./agents/developer.md;
  home.file.".config/nu-agent-dev/agents/orchestrator.md".source = ./agents/orchestrator.md;
  home.file.".config/nu-agent-dev/agents/reviewer.md".source = ./agents/reviewer.md;

  home.file.".config/nu-agent-dev/plugins/terminal-report/mod.nu".source = ./plugins/terminal-report/mod.nu;
  home.file.".config/nu-agent-dev/plugins/greeter/mod.nu".source = ./plugins/greeter/mod.nu;
  home.file.".config/nu-agent-dev/plugins/prompt-augment/mod.nu".source = ./plugins/prompt-augment/mod.nu;
  home.file.".config/nu-agent-dev/plugins/lifecycle/mod.nu".source = ./plugins/lifecycle/mod.nu;
  home.file.".config/nu-agent-dev/plugins/shell-out/mod.nu".source = ./plugins/shell-out/mod.nu;
  home.file.".config/nu-agent-dev/plugins/config-reader/mod.nu".source = ./plugins/config-reader/mod.nu;
  home.file.".config/nu-agent-dev/plugins/weather/mod.nu".source = ./plugins/weather/mod.nu;
}
