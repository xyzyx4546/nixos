{
  pkgs,
  lib,
  config,
  ...
}: {
  options.backup = {
    paths = lib.mkOption {
      type = with lib.types; listOf str;
      default = [];
      description = "List of paths to include in backups.";
    };
    localOnlyPaths = lib.mkOption {
      type = with lib.types; listOf str;
      default = [];
      description = "List of paths to include in local-only backups.";
    };
    exclude = lib.mkOption {
      type = with lib.types; listOf str;
      default = [];
      description = "List of patterns or paths to exclude from backups.";
    };
    databases = lib.mkOption {
      type = with lib.types; listOf str;
      default = [];
      description = "List of PostgreSQL database names to include in backups.";
    };
  };

  config = {
    fileSystems."/mnt/backup" = {
      device = "/dev/disk/by-label/BACKUP";
      fsType = "ext4";
      options = ["defaults" "noatime" "nofail"];
    };

    services = {
      postgresqlBackup = {
        enable = true;
        compression = "zstd";
        startAt = "01:00:00";
        inherit (config.backup) databases;
      };

      restic.backups = let
        passwordFile = config.sops.secrets."restic/password".path;
        timerConfig = {
          OnCalendar = "02:00:00";
          Persistent = true;
        };
        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
          "--keep-yearly 100"
        ];
        inherit (config.backup) exclude;
      in {
        "local" = {
          inherit passwordFile timerConfig pruneOpts exclude;
          paths = [config.services.postgresqlBackup.location] ++ config.backup.paths ++ config.backup.localOnlyPaths;
          repository = "/mnt/backup";
        };
        "b2" = {
          inherit passwordFile timerConfig pruneOpts exclude;
          paths = [config.services.postgresqlBackup.location] ++ config.backup.paths;
          # using s3 due to issues with the current restic b2 library
          # https://restic.readthedocs.io/en/stable/030_preparing_a_new_repo.html#backblaze-b2
          repository = "s3:s3.eu-central-003.backblazeb2.com/sanctuary-zero/server";
          environmentFile = config.sops.secrets."restic/b2".path;
        };
      };
    };

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "restore-db" ''
        files=("$@")
        [ ''${#files[@]} -eq 0 ] && files=("${config.services.postgresqlBackup.location}"/*.sql.zstd)

        for file in "''${files[@]}"; do
          [[ "$file" != *.sql.zstd ]] && file="${config.services.postgresqlBackup.location}/$file.sql.zstd"
          db=$(basename "$file" .sql.zstd)

          if [ ! -f "$file" ]; then
            echo "Error: Backup '$file' not found" >&2
            continue
          fi

          printf "Restoring '%s'..." "$db"
          if sudo -u postgres psql -v ON_ERROR_STOP=1 -d postgres -c "DROP DATABASE IF EXISTS \"$db\" WITH (FORCE);" > /dev/null \
            && zstd -dc "$file" | sudo -u postgres psql -v ON_ERROR_STOP=1 -d postgres > /dev/null; then
            printf "\r\033[K✓ Restored '%s'\n" "$db"
          else
            printf "\r\033[K✗ Failed to restore '%s'\n" "$db" >&2
          fi
        done
      '')
    ];
  };
}
