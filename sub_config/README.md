Для чистоты и масштабируемости вашего репозитория рекомендую организовать папку modules/ по функциональным доменам: core/ (база), hardware/ (железо), desktop/ (окружение) и programs/ (софт).
Ниже приведена проверенная схема нейминга модулей и опций mySystem.*, которая легко ложится на вашу текущую структуру (modules/plasma и modules/pipewire).

1. Базовая система (modules/core/)

Эти модули обычно включаются по умолчанию (default = true) для всех устройств:
• nix.nix (mySystem.core.nix) — настройки Flakes, автоочистка хранилища (gc), оптимизация (auto-optimise-store) и утилита nh.
• locale.nix (mySystem.core.locale) — часовой пояс, локали ru_RU.UTF-8, настройки раскладки в TTY.
• users.nix (mySystem.core.users) — создание пользователя jenya, группы (wheel, networkmanager), оболочка zsh и общие шрифты.
• network.nix (mySystem.core.network) — NetworkManager, настройки файрвола и openssh.

2. Оборудование и периферия (modules/hardware/)

Включаются в зависимости от начинки конкретного ПК или ноутбука:
• audio.nix (mySystem.hardware.audio) — ваш текущий модуль pipewire и rtkit.
• bluetooth.nix (mySystem.hardware.bluetooth) — настройки hardware.bluetooth, автозапуск и сохранение состояния rfkill.
• graphics.nix (mySystem.hardware.graphics) — драйверы видеокарт (amd, nvidia, intel), поддержка 32-bit (Vulkan/OpenGL) для игр.
• laptop.nix (mySystem.hardware.laptop) — управление питанием (TLP / power-profiles-daemon), настройки тачпада и подсветки экрана (только для ноутбука).

3. Графическая среда (modules/desktop/)

Включаются только на машинах с монитором (на сервере остаются в false):
• plasma.nix (mySystem.desktop.plasma) — ваш текущий модуль KDE Plasma 6, экран входа и привязка plasma-manager.
• fonts.nix (mySystem.desktop.fonts) — наборы шрифтов (noto, hack, paratype, corefonts), которые не нужны на безголовом сервере.

4. Прикладной софт и сервисы (modules/programs/ или modules/services/)

Позволяют гибко собирать набор программ под задачи машины:
• gaming.nix (mySystem.programs.gaming) — Steam, Gamemode, MangoHud, Wine.
• dev.nix (mySystem.programs.dev) — Docker / Podman, Git, VS Code, компиляторы и SDK.
• virtualisation.nix (mySystem.services.virtualisation) — QEMU/KVM, libvirtd, virt-manager.

Как это будет выглядеть в файле хоста (hosts/laptop/default.nix)

Когда вы разнесете настройки по таким модулям, конфиг любого нового компьютера превратится в компактную панель управления:
nix
{ ... }:
{
  imports = [
    ./hardware.nix
    ./disko.nix
    ./preservations.nix
  ];

  mySystem = {
    desktop.plasma.enable = true;
    desktop.fonts.enable = true;

    hardware = {
      audio.enable = true;
      bluetooth.enable = true;
      graphics.enable = true;
      laptop.enable = true;
    };

    programs = {
      dev.enable = true;
      gaming.enable = false;
    };
  };
}
Используйте код с осторожностью.
Хотите, я помогу:
• Настроить автоматический импорт всех подпапок в modules/default.nix (чтобы не прописывать каждый новый файл вручную)
• Разбить ваш текущий hosts/laptop/configuration.nix на первые базовые модули (core/, hardware/, desktop/)?


# nixos-conf


# ГЛАВНОЕ

ИСПОЛЬЗОВАТЬ ВЕРСИЮ 24.05

а потом последовательно обновлять, исправляя изменения конфигурации

## Временно отключено

1. cataclysm-dda
2. easyocr

## add to main contig

```
tesseract
kdePackages.qrca
```

```nix
services.displayManager = {
  defaultSession = "plasma";
  sddm.wayland.enable = true;
  sddm.enable = true;
  # plasma-login-manager.enable = true;
  autoLogin = {
    enable = false;
    user = "jenya";
  };
  # Enable touchpad support (enabled default in most desktopManager).
  # libinput.enable = true;
};
```


easyatag add to main conf
