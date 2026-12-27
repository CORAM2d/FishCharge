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
  <a href="https://github.com/CORAM2d/FishCharge/archive/refs/heads/main.zip"><b>Pobierz</b></a> ·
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

## Instalacja

Aplikacja jest kompilowana z kodu źródłowego bezpośrednio na Twoim Macu.

1. Zainstaluj narzędzia programistyczne Apple (tylko raz):
   ```bash
   xcode-select --install
   ```
2. Pobierz [archiwum z kodem](https://github.com/CORAM2d/FishCharge/archive/refs/heads/main.zip) i rozpakuj do folderu Pobrane rzeczy (`Downloads`). Powstanie folder `FishCharge-main`.
3. Uruchom instalator w Terminalu, wpisz hasło administratora i zezwól na powiadomienia:
   ```bash
   bash ~/Downloads/FishCharge-main/install.sh
   ```
4. W ustawieniach FishCharge włącz uruchamianie przy logowaniu.
5. W ustawieniach baterii macOS ustaw wbudowany limit na 100%, aby oba limity nie kolidowały ze sobą.

**Aktualizacja:** usuń stary folder `FishCharge-main` z pobranych rzeczy, rozpakuj nowe archiwum i powtórz krok 3.

**Sprawdzenie:** ustaw limit nieco poniżej bieżącego poziomu baterii i podłącz kabel. W menu powinna pojawić się informacja o zatrzymaniu ładowania.

**Odinstalowanie:** wyłącz uruchamianie przy logowaniu w ustawieniach FishCharge, a następnie wykonaj `bash ~/Downloads/FishCharge-main/uninstall.sh`.

## Jak to działa

Usługa z uprawnieniami root co 5 sekund sprawdza poziom baterii i steruje kontrolerem zasilania (SMC). Aplikacja na pasku menu odpowiada za ustawienia i powiadomienia. Tryb jest wybierany automatycznie:

- **Zwykły.** Po osiągnięciu limitu ładowanie się zatrzymuje, a Mac działa z sieci. W czasie snu Mac się nie ładuje.
- **Zasilacz.** Dla oprogramowania układowego, które blokuje bezpośrednie sterowanie ładowaniem. Po osiągnięciu limitu Mac przechodzi na baterię, a poniżej limitu wraca do zasilania z sieci, więc bateria wykonuje małe cykle. W czasie snu limit nie działa, a Mac z zamkniętą pokrywą i zewnętrznym monitorem może zasnąć.

## Warto wiedzieć

- FishCharge używa nieudokumentowanych kluczy SMC. Aktualizacja macOS może je zmienić i limit przestanie działać.
- macOS 26.4 i nowsze mają [wbudowany limit ładowania](https://support.apple.com/102338) od 80 do 100%. Jeśli Ci wystarcza, jest pewniejszy niż aplikacje innych firm.
- Aplikacja nie jest powiązana z Apple i jest udostępniana bez gwarancji.

## Rozwiązywanie problemów

Sprawdź dziennik usługi: `/var/log/fishcharge.log`. Następnie utwórz [zgłoszenie](../../issues) i podaj model Maca, wersję macOS oraz komunikaty z Terminala.

## Struktura projektu

```
Sources/App/      aplikacja na pasku menu
Sources/Helper/   usługa sterująca ładowaniem
Sources/Shared/   wspólne ustawienia i odczyt baterii
Resources/        ikona, Info.plist, opis usługi
docs/             obrazy do tej strony
build.sh          kompilacja FishCharge.app
install.sh        kompilacja i instalacja
uninstall.sh      odinstalowanie
```

## Licencja

[MIT](LICENSE) © 2026 CORAM2d
