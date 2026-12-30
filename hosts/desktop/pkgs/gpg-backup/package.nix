{
  lib,
  stdenvNoCC,
  makeWrapper,
  installShellFiles,
  gnupg,
  gnutar,
  zstd,
  age,
  coreutils,
  gawk,
}:

stdenvNoCC.mkDerivation {
  pname = "gpg-backup";
  version = "0.2.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./gpg-backup.sh
      ./completions
    ];
  };

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 gpg-backup.sh $out/bin/gpg-backup

    wrapProgram $out/bin/gpg-backup \
      --prefix PATH : ${
        lib.makeBinPath [
          gnupg
          gnutar
          zstd
          age
          coreutils
          gawk
        ]
      }

    installShellCompletion --cmd gpg-backup \
      --bash completions/gpg-backup.bash \
      --zsh completions/_gpg-backup \
      --fish completions/gpg-backup.fish

    runHook postInstall
  '';

  meta = {
    description = "CLI utility for creating, verifying, and restoring encrypted GnuPG backups in RAM";
    license = lib.licenses.mit;
    mainProgram = "gpg-backup";
    platforms = lib.platforms.linux;
  };
}
