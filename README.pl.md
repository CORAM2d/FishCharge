<p align="center"><a href="README.md">English</a> · <b>Polski</b> · <a href="README.ru.md">Русский</a></p>

<p align="center">
  <img src="docs/icon.png" width="128" alt="Ikona FishCharge">
</p>

<h1 align="center">FishCharge</h1>

<p align="center">
  Ogranicza ładowanie baterii MacBooka i pokazuje jej poziom z małą rybką na pasku menu.<br>
  <b>Procesor Apple M · macOS 13 lub nowszy · Swift</b>
</p>

<p align="center">
  <a href="../../releases/latest"><b>Pobierz</b></a> ·
  <a href="#instalacja">Instalacja</a> ·
  <a href="CHANGELOG.pl.md">Co nowego</a>
</p>

## Funkcje

- **Limit ładowania** od 50 do 100%. Działa także po zamknięciu aplikacji.
- **Powiadomienia** o osiągnięciu limitu i o spadku baterii do 20%.
- **Tryb niskiego zużycia energii** można przełączać z menu ikony. Przy 50% baterii FishCharge zapyta, czy go włączyć.
- **Uruchamianie przy logowaniu.**
- **Języki interfejsu:** angielski, polski, hiszpański, japoński i rosyjski.

## Ikona

| Wygląd | Niskie zużycie energii | Zasilanie |
|:---:|---|---|
| <img src="docs/status-green-battery.png" width="66" alt="Zielona bateria, czarna rybka"> | wyłączone | z baterii |
| <img src="docs/status-green-charging.png" width="66" alt="Zielona bateria, czerwona rybka"> | wyłączone | ładowarka podłączona |
| <img src="docs/status-yellow-battery.png" width="66" alt="Żółta bateria, czarna rybka"> | włączone | z baterii |
| <img src="docs/status-yellow-charging.png" width="66" alt="Żółta bateria, czerwona rybka"> | włączone | ładowarka podłączona |

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/settings-pl.png" width="440" alt="Ustawienia FishCharge z przykładowymi danymi baterii">
</p>

## Instalacja

Terminal nie jest potrzebny.

1. Pobierz `FishCharge-….zip` z sekcji [Releases](../../releases/latest) i kliknij dwukrotnie, aby rozpakować.
2. Otwórz `FishCharge.app`.
3. Za pierwszym razem macOS zablokuje aplikację, ponieważ nie jest podpisana płatnym certyfikatem Apple Developer. Kliknij **Gotowe**, a nie przycisk przenoszenia do Kosza.
4. Otwórz **Ustawienia systemowe → Prywatność i ochrona**, przewiń w dół i kliknij **Otwórz mimo to**. Wpisz hasło i potwierdź. Przycisk jest widoczny przez około godzinę od próby otwarcia aplikacji.
5. FishCharge zaproponuje instalację. Kliknij **Zainstaluj** i wpisz hasło administratora w oknie systemowym. Aplikacja skopiuje się do folderu Aplikacje, zainstaluje usługę ładowania i uruchomi się ponownie. Następnie zezwól na powiadomienia.
6. W ustawieniach FishCharge włącz uruchamianie przy logowaniu, a w ustawieniach baterii macOS ustaw wbudowany limit na 100%, aby oba limity nie kolidowały ze sobą.

Kroki 3 i 4 są zgodne z [instrukcją Apple](https://support.apple.com/guide/mac-help/mh40616/mac). Rób tak tylko z aplikacjami, którym ufasz: cały kod źródłowy FishCharge jest w tym repozytorium.

**Aktualizacja:** zamknij FishCharge, pobierz i otwórz nową wersję, a następnie kliknij **Zainstaluj**. macOS może ponownie wymagać kroków 3 i 4.

**Sprawdzenie:** ustaw limit nieco poniżej bieżącego poziomu baterii i podłącz kabel. W menu powinna pojawić się informacja o zatrzymaniu ładowania.

**Odinstalowanie:** wybierz w ustawieniach **Odinstaluj FishCharge…**. Usunie to usługę i aplikację.

<details>
<summary><b>Kompilacja z kodu źródłowego</b></summary>

Zainstaluj narzędzia Apple poleceniem `xcode-select --install`, pobierz kod źródłowy i uruchom w jego folderze:

```bash
bash install.sh
```
</details>

## Jak to działa

Usługa z uprawnieniami root co 5 sekund sprawdza poziom baterii i steruje kontrolerem zasilania (SMC). Aplikacja na pasku menu odpowiada za ustawienia i powiadomienia. Tryb jest wybierany automatycznie:

- **Zwykły.** Po osiągnięciu limitu ładowanie się zatrzymuje, a Mac działa z sieci. W czasie snu Mac się nie ładuje.
- **Zasilacz.** Dla oprogramowania układowego, które blokuje bezpośrednie sterowanie ładowaniem. Po osiągnięciu limitu Mac przechodzi na baterię, a poniżej limitu wraca do zasilania z sieci, więc bateria wykonuje małe cykle. W czasie snu limit nie działa, a Mac z zamkniętą pokrywą i zewnętrznym monitorem może zasnąć.

## Warto wiedzieć

- FishCharge używa nieudokumentowanych kluczy SMC. Aktualizacja macOS może je zmienić i limit przestanie działać.
- macOS 26.4 i nowsze mają [wbudowany limit ładowania](https://support.apple.com/102338) od 80 do 100%. Jeśli Ci wystarcza, jest pewniejszy niż aplikacje innych firm.
- Aplikacja nie jest powiązana z Apple i jest udostępniana bez gwarancji.

## Rozwiązywanie problemów

Sprawdź dziennik usługi: `/var/log/fishcharge.log`. Jeśli nie pomoże **Zainstaluj lub napraw…** w ustawieniach, utwórz [zgłoszenie](../../issues) i podaj model Maca i wersję macOS.

## Struktura projektu

```
Sources/App/      aplikacja na pasku menu
Sources/Helper/   usługa sterująca ładowaniem
Sources/Shared/   wspólne ustawienia i odczyt baterii
Resources/        ikona, Info.plist, opis usługi
Tools/            zrzuty ekranu i opisy wydań
docs/             obrazy do tej strony
build.sh          kompilacja FishCharge.app
install.sh        kompilacja i instalacja
uninstall.sh      odinstalowanie
```

## Licencja

[MIT](LICENSE) © 2026 CORAM2d
