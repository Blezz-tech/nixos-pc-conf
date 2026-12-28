{
  lib,
  python3Packages,
  yubikey-manager,
}:

python3Packages.buildPythonApplication {
  pname = "yk-check-hmac";
  version = "0.1.0";
  pyproject = true;

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./main.py
      ./pyproject.toml
    ];
  };

  build-system = with python3Packages; [
    setuptools
  ];

  # Гарантируем наличие ykman в PATH при запуске программы из любого окружения
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ yubikey-manager ])
  ];

  # В исходниках нет юнит-тестов, но проверка импорта модуля в nixpkgs обязательна
  pythonImportsCheck = [ "main" ];

  meta = {
    description = "Interactive CLI tool to verify YubiKey OTP HMAC-SHA1 slot backups";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "yk-check-hmac";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
