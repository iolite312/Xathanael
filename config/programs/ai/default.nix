{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    claude-code
    opencode
    mcp-searxng
  ];
}
