{ config, pkgs, ... }:

let
  databaseEnvironmentFile = "/var/lib/secrets/traccar.env";
in
{
  services.traccar = {
    enable = true;
    environmentFile = databaseEnvironmentFile;

    settings = {
      # Database
      database = {
        driver = "org.postgresql.Driver";
        url = "jdbc:postgresql://127.0.0.1:5432/traccar";
        user = "traccar";
        password = "$TRACCAR_DB_PASSWORD";

        memory = "false";
        registerUnknown = "false";
        saveOriginal = "false";
        saveEmpty = "false";

        maxPoolSize = "20";

        # Low-latency database writes
        positionBatchInterval = "0";

        # Allow retrieval of old last-known locations
        positionPeriod = "0";
      };

      # Server
      server = {
        buffering.threshold = "0";
        statistics = "";
      };

      # Only enable the official Traccar Client protocol
      protocols.enable = "osmand";

      # Keep the existing Tailscale access through the host firewall.
      osmand = {
        port = "5055";
        minAccuracy = "0";
      };

      # Device connection status
      status = {
        timeout = "300";
        ignoreOffline = "osmand";
      };

      # Web interface, API and WebSocket
      web = {
        port = "8082";

        console = "false";

        sessionTimeout = "604800";
        sameSiteCookie = "Lax";

        shareDevice.commands = "false";
        shareDevice.reports = "false";

        mcp.enable = "false";
        showUnknownDevices = "false";
      };

      # Position filtering
      filter = {
        enable = "true";

        zero = "true";
        future = "300";

        # Keep stationary and offline-uploaded positions
        duplicate = "false";
        outdated = "false";
        static = "false";
        distance = "0";
        minPeriod = "0";
        past = "0";
      };

      # Do not modify actual GPS coordinates
      coordinates.filter = "false";

      # Disable external location services
      geocoder = {
        enable = "false";
        ignorePositions = "true";
        onRequest = "false";
      };

      geolocation.enable = "false";
      mapMatcher.enable = "false";
      speedLimit.enable = "false";

      # Prevent automatic OIDC account creation
      openid.allowRegistration = "false";

      # Limit expensive history requests
      report.maxPositions = "50000";

      # Notifications
      notificator.types = "web,mail";

      # Privacy and computed-attribute restrictions
      processing = {
        remoteAddress.enable = "false";

        computedAttributes = {
          localVariables = "false";
          loops = "false";
          newInstanceCreation = "false";
        };
      };

      # Logging through systemd journal
      logger = {
        console = "true";
        level = "warning";
        queries = "false";
        fullStackTraces = "false";
      };
    };
  };

  # PostgreSQL database
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_17;

    # Listen on localhost only
    enableTCPIP = false;

    ensureDatabases = [ "traccar" ];

    ensureUsers = [
      {
        name = "traccar";
        ensureDBOwnership = true;
      }
    ];

    authentication = ''
      host traccar traccar 127.0.0.1/32 scram-sha-256
    '';
  };

  systemd.services.traccar-db-password = {
    description = "Set the Traccar PostgreSQL role password";
    requires = [ "postgresql.target" ];
    after = [ "postgresql.target" ];
    partOf = [ "postgresql.target" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      User = "postgres";
      EnvironmentFile = databaseEnvironmentFile;
    };

    # psql hashes the password before sending it to PostgreSQL.
    script = ''
      set -o pipefail
      : "''${TRACCAR_DB_PASSWORD:?missing Traccar database password}"
      printf '%s\n' "$TRACCAR_DB_PASSWORD" "$TRACCAR_DB_PASSWORD" |
        ${config.services.postgresql.finalPackage}/bin/psql \
          --no-psqlrc --set=ON_ERROR_STOP=1 --dbname=postgres --command='\password traccar'
    '';
  };

  systemd.services.traccar = {
    requires = [ "traccar-db-password.service" ];
    after = [ "traccar-db-password.service" ];
  };

  # Automatic daily database backups
  services.postgresqlBackup = {
    enable = true;
    databases = [ "traccar" ];
    startAt = "*-*-* 03:00:00";
    location = "/var/backup/postgresql";
    compression = "gzip";
  };

  systemd.services.postgresqlBackup-traccar.after = [ "postgresql.target" ];
}
