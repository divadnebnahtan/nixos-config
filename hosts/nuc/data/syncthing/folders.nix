{
  suncthan = {
    id = "suncthan";
    label = "Sync";
    path = "/srv/syncthing/Sync";
    devices = [ "desktop" "laptop" "iphone" "pixel" ];
    ignorePerms = true;
  };

  obssync = {
    id = "obssync";
    label = "Obsidian";
    path = "/srv/syncthing/Obsidian";
    devices = [ "desktop" "laptop" "iphone" "pixel" ];
    ignorePerms = true;
  };
  
  musicsync = {
    id = "musicsync";
    label = "Music";
    path = "/srv/media/music";
    devices = [ "desktop" "laptop" ];
    ignorePerms = true;
  };
}
