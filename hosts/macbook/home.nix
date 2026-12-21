{
  username,
  ...
}:
{
  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "24.11";

  imports = [
    ../../home/modules/dev
    ../../home/modules/shell
    ../../home/modules/programs
    ../../home/modules/darwin
  ];
}
