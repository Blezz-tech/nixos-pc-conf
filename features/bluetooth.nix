# features/bluetooth.nix
{ ... }:
{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true; # Гарантирует включение контроллера при старте системы
      settings = {
        General = {
          Name = "Hello";
          ControllerMode = "dual";
          FastConnectable = true;
          Experimental = true;
          KernelExperimental = true; # Включает экспериментальные фичи на уровне ядра (например, ISO-каналы для LE Audio)
        };
        Policy = {
          AutoEnable = true;
        };
      };
    };

    # Можно добавить прямо в features/bluetooth.nix (или в features/pipewire.nix)
    services.pipewire.wireplumber.extraConfig."10-bluez" = {
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [
          "a2dp_sink"
          "a2dp_source"
          "bap_sink"
          "bap_source"
          "hsp_hs"
          "hsp_ag"
          "hfp_hf"
          "hfp_ag"
        ];
      };
    };

    # Отключаем автозасыпание для драйвера btusb
    boot.extraModprobeConfig = ''
      options btusb enable_autosuspend=0
    '';
  };
}
