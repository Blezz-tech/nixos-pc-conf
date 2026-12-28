#!/usr/bin/env python3
import getpass
import hashlib
import hmac
import os
import subprocess
import sys


def main() -> None:
    slot = (
        input("Введите номер слота (1 или 2) [по умолчанию 2]: ").strip() or "2"
    )
    if slot not in ("1", "2"):
        print("Ошибка: номер слота должен быть 1 или 2.", file=sys.stderr)
        sys.exit(1)

    secret_hex = (
        getpass.getpass("Введите 40 символов из бэкапа (ввод скрыт): ")
        .strip()
        .replace(" ", "")
    )
    try:
        secret_bytes = bytes.fromhex(secret_hex)
        if len(secret_bytes) != 20:
            raise ValueError
    except ValueError:
        print(
            "Ошибка: секрет должен содержать ровно 40 hex-символов (0-9, a-f).",
            file=sys.stderr,
        )
        sys.exit(1)

    challenge_bytes = os.urandom(8)
    challenge_hex = challenge_bytes.hex()

    expected = hmac.new(secret_bytes, challenge_bytes, hashlib.sha1).hexdigest()

    print(f"Коснитесь YubiKey (проверка слота {slot}), когда он замигает...")
    try:
        actual = subprocess.check_output(
            ["ykman", "otp", "calculate", slot, challenge_hex], text=True
        ).strip()
    except subprocess.CalledProcessError:
        print(
            f"Ошибка при обращении к слоту {slot}. Проверьте, настроен ли он.",
            file=sys.stderr,
        )
        sys.exit(1)

    if hmac.compare_digest(expected.lower(), actual.lower()):
        print(
            f"ВСЁ ВЕРНО! Секрет на YubiKey (слот {slot}) и в вашем бэкапе полностью совпадают."
        )
    else:
        print(
            f"ОШИБКА! Ключи не совпадают. Перепроверьте символы или перезапишите слот {slot}.",
            file=sys.stderr,
        )
        sys.exit(1)


if __name__ == "__main__":
    main()
