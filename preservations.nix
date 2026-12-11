{
  # boot.tmp.cleanOnBoot = true;

  preservation = {
    enable = true;

    preserveAt."/persistent" = {
      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
          how = "symlink";
        }
      ];

      directories = [
        "/var/lib/systemd/timers"
        "/var/lib/systemd/rfkill"
        "/var/lib/nixos"
        "/var/log"
        "/var/lib/bluetooth"
        "/etc/NetworkManager/system-connections"
        # "/tmp"
      ];

      users.jenya = {
        files = [ ];

        directories = [
          ".local/state/wireplumber"
          "media"
          "downloads"
        ];
      };
    };
  };

  # Корректная запись machine-id в /persistent при первой загрузке и последующих стартах
  systemd.services.systemd-machine-id-commit = {
    unitConfig.ConditionPathIsMountPoint = [
      ""
      "/persistent/etc/machine-id"
    ];
    serviceConfig.ExecStart = [
      ""
      "systemd-machine-id-setup --commit --root /persistent"
    ];
  };
}
