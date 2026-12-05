{ ... }:
{
  services.syncthing = {
    enable = true;

    user = "nathan";
    dataDir = "/home/nathan";
    configDir = "/home/nathan/.config/syncthing";

    openDefaultPorts = true;

    overrideDevices = true;
    overrideFolders = true;
  };
}
