{ pkgs, unstable, ...}:

{
  services.postgresql = {
    enable = true;
    package = unstable.postgresql_19;

    ensureDatabases = [
      "siya"
    ];
    ensureUsers = [
      {
        name = "nathan";
      }
    ];
  };
}
