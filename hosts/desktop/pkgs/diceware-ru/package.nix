{ pkgs }:

pkgs.runCommand "diceware-ru-wordlist" {
  src = ./diceware.ru.txt;
} ''
  mkdir -p $out/share/keepassxc/wordlists
  cp $src $out/share/keepassxc/wordlists/diceware.ru.txt
''
