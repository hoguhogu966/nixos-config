# Penpot — design & prototyping platform (components:
# frontend, backend, exporter, mcp, postgres, valkey, mailcatch + nginx).
# The version is pinned here (not via the env file) so a stale
# PENPOT_VERSION in ~/src/tool/penpot/.env cannot keep vulnerable images
# deployed; only the secret key comes from the .env, substituted at
# runtime. nginx.conf and the nginx-overrides
# directory stay in ~/src/tool/penpot.
{ config, ... }:
let
  # >= 2.18.7: fixes GHSA-pf4p-35w6-gcqc (2.18.6) and
  # GHSA-9wg6-cgj3-jccq (2.18.7). Bump here, never via the env file.
  version = "2.18.7";

  # Shared environment blocks (shared by containers).
  penpotFlags = {
    PENPOT_FLAGS = "disable-email-verification disable-registration enable-smtp enable-prepl-server enable-mcp";
  };
  penpotPublicUri = {
    PENPOT_PUBLIC_URI = "https://penpot.ns-siokon.f5.si";
  };
  penpotHttpBodySize = {
    PENPOT_HTTP_SERVER_MAX_BODY_SIZE = "367001600";
    PENPOT_HTTP_SERVER_MAX_MULTIPART_BODY_SIZE = "367001600";
  };
  penpotSecretKey = {
    PENPOT_SECRET_KEY = "\${PENPOT_SECRET_KEY}";
  };
in
{
  services.containerProjects.penpot = {
    envFile = "${config.home.homeDirectory}/src/tool/penpot/.env";

    network = "penpot";

    containers.penpot-frontend = {
      image = "penpotapp/frontend:${version}";
      restart = "always";
      volumes = [ "penpot_assets:/opt/data/assets" ];
      dependsOn = [
        "penpot-backend"
        "penpot-exporter"
        "penpot-mcp"
      ];
      environment = penpotFlags // penpotHttpBodySize // penpotPublicUri;
    };

    containers.penpot-backend = {
      image = "penpotapp/backend:${version}";
      restart = "always";
      volumes = [ "penpot_assets:/opt/data/assets" ];
      waitHealthy = [
        "penpot-postgres"
        "penpot-valkey"
      ];
      environment = {
        JVM_OPTS = "-Xmx1g -XX:MaxMetaspaceSize=512m";

        # Database connection parameters.
        PENPOT_DATABASE_URI = "postgresql://penpot-postgres/penpot";
        PENPOT_DATABASE_USERNAME = "penpot";
        PENPOT_DATABASE_PASSWORD = "penpot";

        # Valkey is used for the websockets notifications.
        PENPOT_REDIS_URI = "redis://penpot-valkey/0";

        # Filesystem-based asset storage in a docker volume.
        PENPOT_OBJECTS_STORAGE_BACKEND = "fs";
        PENPOT_OBJECTS_STORAGE_FS_DIRECTORY = "/opt/data/assets";

        PENPOT_TELEMETRY_ENABLED = "true";
        PENPOT_TELEMETRY_REFERER = "compose";

        # Mail goes to the local mailcatcher while no real SMTP is set up.
        PENPOT_SMTP_DEFAULT_FROM = "no-reply@example.com";
        PENPOT_SMTP_DEFAULT_REPLY_TO = "no-reply@example.com";
        PENPOT_SMTP_HOST = "penpot-mailcatch";
        PENPOT_SMTP_PORT = "1025";
        PENPOT_SMTP_USERNAME = "";
        PENPOT_SMTP_PASSWORD = "";
        PENPOT_SMTP_TLS = "false";
        PENPOT_SMTP_SSL = "false";
      }
      // penpotFlags
      // penpotPublicUri
      // penpotHttpBodySize
      // penpotSecretKey;
    };

    containers.penpot-mcp = {
      image = "penpotapp/mcp:${version}";
      restart = "always";
    };

    containers.penpot-exporter = {
      image = "penpotapp/exporter:${version}";
      restart = "always";
      waitHealthy = [ "penpot-valkey" ];
      environment = {
        # Internal docker network to the frontend.
        PENPOT_INTERNAL_URI = "http://penpot-frontend:8080";
        PENPOT_REDIS_URI = "redis://penpot-valkey/0";
      }
      // penpotSecretKey
      // penpotPublicUri;
    };

    containers.penpot-postgres = {
      image = "postgres:15";
      restart = "always";
      extraOptions = [ "--stop-signal=SIGINT" ];
      healthcheck = {
        cmd = "pg_isready -U penpot";
        interval = "2s";
        timeout = "10s";
        retries = "5";
        start-period = "2s";
      };
      volumes = [ "penpot_postgres_v15:/var/lib/postgresql/data" ];
      environment = {
        POSTGRES_INITDB_ARGS = "--data-checksums";
        POSTGRES_DB = "penpot";
        POSTGRES_USER = "penpot";
        POSTGRES_PASSWORD = "penpot";
      };
    };

    containers.penpot-valkey = {
      image = "valkey/valkey:8.1";
      restart = "always";
      healthcheck = {
        cmd = "valkey-cli ping | grep PONG";
        interval = "1s";
        timeout = "3s";
        retries = "5";
        start-period = "3s";
      };
      environment = {
        VALKEY_EXTRA_FLAGS = "--maxmemory 128mb --maxmemory-policy volatile-lfu";
      };
    };

    containers.penpot-mailcatch = {
      image = "sj26/mailcatcher:latest";
      restart = "always";
      extraOptions = [ "--expose=1025" ];
      ports = [ "127.0.0.1:1080:1080" ];
    };

    containers.nginx = {
      image = "nginx:alpine";
      restart = "always";
      ports = [ "127.0.0.1:9002:80" ];
      volumes = [
        "${config.home.homeDirectory}/src/tool/penpot/nginx.conf:/etc/nginx/conf.d/default.conf:ro"
      ];
      dependsOn = [ "penpot-frontend" ];
    };
  };
}
