{ ... }:

{
  services.openssh = {
    enable = true;
    ports = [ 2222 ];
    openFirewall = true;

    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };
}
