{ username, ... }:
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
        "/home"
        # "/tmp"
      ];

      users.${username} = {
        files = [
          ".zsh_history"
          ".config/kwinoutputconfig.json"
        ];

        directories = [
          # Личные папки
          "media"
          "downloads"

          # Безопасность и ключи
          {
            directory = ".ssh";
            mode = "0700";
          }
          {
            directory = ".gnupg";
            mode = "0700";
          }
          ".local/share/kwalletd"
          ".config/keepassxc"

          # Система и разработка
          ".local/state/wireplumber"
          ".local/state/nix"
          ".local/share/nix"
          ".local/share/direnv"
          ".local/share/nvim"
          ".config/Code"

          # KDE и рабочий стол
          ".local/share/Trash"
          ".local/share/baloo"

          # Приложения
          ".config/vivaldi"
          ".config/chromium"
          ".local/share/TelegramDesktop"
          ".config/qBittorrent"
          ".local/share/qBittorrent"
          ".config/obsidian"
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
