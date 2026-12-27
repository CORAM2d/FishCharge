#!/usr/bin/env python3
"""Описание релиза на трёх языках: изменения, установка, скриншот.

Запуск: python3 Tools/release_notes.py <версия> <архив> <папка со скриншотами>
"""
import hashlib
import pathlib
import re
import sys

REPO = "https://github.com/CORAM2d/FishCharge"
APPLE = "https://support.apple.com/guide/mac-help/mh40616/mac"
LANGUAGES = [
    ("en", "English", "CHANGELOG.md", "What’s new", "Installation", "Screenshots (sample battery data)", [
        "Download `{zip}` below, double-click it and open `FishCharge.app`.",
        "macOS will block the first launch because the app has no Apple Developer signature. Click **Done**.",
        "Open **System Settings → Privacy & Security** and click **Open Anyway** ([Apple’s instructions](" + APPLE + ")).",
        "Click **Install** in FishCharge and enter your administrator password.",
    ], "Full instructions", "README.md"),
    ("pl", "Polski", "CHANGELOG.pl.md", "Co nowego", "Instalacja", "Zrzuty ekranu (przykładowe dane baterii)", [
        "Pobierz poniżej `{zip}`, kliknij dwukrotnie i otwórz `FishCharge.app`.",
        "macOS zablokuje pierwsze uruchomienie, ponieważ aplikacja nie ma podpisu Apple Developer. Kliknij **Gotowe**.",
        "Otwórz **Ustawienia systemowe → Prywatność i ochrona** i kliknij **Otwórz mimo to** ([instrukcja Apple](" + APPLE + ")).",
        "Kliknij **Zainstaluj** w FishCharge i wpisz hasło administratora.",
    ], "Pełna instrukcja", "README.pl.md"),
    ("ru", "Русский", "CHANGELOG.ru.md", "Что нового", "Установка", "Скриншоты (данные батареи условные)", [
        "Скачайте ниже `{zip}`, распакуйте двойным щелчком и откройте `FishCharge.app`.",
        "macOS заблокирует первый запуск, потому что у программы нет подписи Apple Developer. Нажмите **«Готово»**.",
        "Откройте **«Системные настройки» → «Конфиденциальность и безопасность»** и нажмите **«Все равно открыть»** ([инструкция Apple](" + APPLE + ")).",
        "Нажмите **«Установить»** в FishCharge и введите пароль администратора.",
    ], "Полная инструкция", "README.ru.md"),
]


def changes(path: str, version: str) -> str:
    text = pathlib.Path(path).read_text(encoding="utf-8")
    match = re.search(rf"^## {re.escape(version)}[ \t]*\n(.*?)(?=^## |\Z)", text, re.M | re.S)
    if not match or not match.group(1).strip():
        sys.exit(f"No {version} entry in {path}")
    return match.group(1).strip()


def main() -> None:
    version, archive, shots = sys.argv[1], pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3])
    parts = []
    for code, name, log, new, install, shot, steps, full, readme in LANGUAGES:
        lines = [f"## {name}", f"### {new}", changes(log, version), f"### {install}"]
        lines.append("\n".join(f"{i}. {s.format(zip=archive.name)}" for i, s in enumerate(steps, 1)))
        lines.append(f"[{full}]({REPO}/blob/v{version}/{readme})")
        images = [n for n in (f"menu-{code}.png", f"settings-{code}.png") if (shots / n).is_file()]
        if images:
            lines.append(f"### {shot}")
            lines += [f'<img src="{REPO}/releases/download/v{version}/{n}" alt="{shot}">' for n in images]
        parts.append("\n\n".join(lines))
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    parts.append(f"SHA-256 `{archive.name}`: `{digest}`")
    print("\n\n---\n\n".join(parts))


main()
