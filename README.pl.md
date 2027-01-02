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
- **Telegram:** kopia każdego powiadomienia przez własnego bota oraz [sterowanie Makiem](#telegram-control): stan, limit ładowania, tryb niskiego zużycia energii, blokada, ekran i wyłączanie.
- **Tryb niskiego zużycia energii** można przełączać z menu ikony. Przy 50% baterii FishCharge zapyta, czy go włączyć.
- **Uaktualnienia z GitHuba:** automatycznie przy każdym uruchomieniu i raz dziennie albo ręcznie, przyciskiem. Tryb wybiera się w ustawieniach.
- **Zużycie energii:** ile energii zużył cały Mac dzisiaj lub w dowolnym okresie.
- **Zastępuje ikonę baterii macOS**, jeśli chcesz: [szczegóły niżej](#replace-battery).
- **Uruchamianie przy logowaniu.**
- **Języki interfejsu:** angielski, polski, hiszpański, japoński i rosyjski.

## Ikona

| Wygląd | Niskie zużycie energii | Zasilanie |
|:---:|---|---|
| | **Z rybką** | |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-green-battery.png" width="66" alt="Zielona bateria, czarna rybka"> | wyłączone | z baterii |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-green-charging.png" width="66" alt="Zielona bateria, czerwona rybka"> | wyłączone | ładowarka podłączona |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-yellow-battery.png" width="66" alt="Żółta bateria, czarna rybka"> | włączone | z baterii |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-yellow-charging.png" width="66" alt="Żółta bateria, czerwona rybka"> | włączone | ładowarka podłączona |
| | **Klasyczna** | |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-battery.png" width="66" alt="Klasyczna czarna bateria bez rybki"> | wyłączone | z baterii |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-charging.png" width="66" alt="Klasyczna bateria z błyskawicą"> | wyłączone | ładowarka podłączona |
| <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/icon-classic-hold.png" width="66" alt="Klasyczna bateria z zieloną błyskawicą"> | wyłączone | ładowarka podłączona, limit osiągnięty |
| <img src="docs/icon-classic-yellow-battery.png" width="66" alt="Klasyczna żółta bateria bez rybki"> | włączone | z baterii |
| <img src="docs/icon-classic-yellow-charging.png" width="66" alt="Klasyczna żółta bateria z błyskawicą"> | włączone | ładowarka podłączona |
| <img src="docs/icon-classic-yellow-hold.png" width="66" alt="Klasyczna żółta bateria z zieloną błyskawicą"> | włączone | ładowarka podłączona, limit osiągnięty |

Klasyczna ikona nie ma rybki i używa kolorów macOS: zwykle jest biała lub czarna, żółta w trybie niskiego zużycia energii, a czerwona, gdy macOS zgłasza niski poziom baterii. Gdy ładowarka jest podłączona, widać błyskawicę. Inaczej niż w macOS błyskawica zmienia kolor na zielony, gdy bateria osiągnie limit. Klasyczną ikonę włącza się w ustawieniach.

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/menu-pl.png" alt="Menu FishCharge z przykładowymi danymi baterii">
</p>

<p align="center">
  <img src="https://github.com/CORAM2d/FishCharge/releases/latest/download/settings-pl.png" width="440" alt="Ustawienia FishCharge z przykładowymi danymi baterii">
</p>

<a id="replace-battery"></a>
### Zamiast ikony baterii macOS

Włącz w ustawieniach **Zastąp ikonę baterii macOS**. macOS ukryje własną ikonę baterii, a ikona FishCharge stanie tuż obok Centrum sterowania. Hasło nie jest potrzebne.

- Po zamknięciu FishCharge lub wyłączeniu tej opcji ikona macOS wraca. W macOS 26 zostaje też wtedy, gdy ikona FishCharge jest wyłączona w **Ustawienia systemowe → Pasek menu**.
- Ikonę nadal można przesunąć myszą z klawiszem ⌘. Przy następnym uruchomieniu wróci do Centrum sterowania.
- Na prawo od Centrum sterowania i zegara nic nie może stać: to miejsce macOS zachowuje dla siebie. W macOS 15 między FishCharge a Centrum sterowania może też zostać ikona Spotlight.
- Jeśli ikona macOS nie wróci, włącz ją w **Ustawienia systemowe → Pasek menu** (przed macOS 26: **Centrum sterowania**).

## Instalacja

1. **Sprawdź, czy potrzebujesz Xcode.** Do gotowej aplikacji nie potrzeba ani Xcode, ani Terminala: przejdź do kroku 2. Tylko jeśli chcesz zbudować FishCharge z kodu źródłowego, najpierw zainstaluj narzędzia Apple poleceniem `xcode-select --install` i skorzystaj z sekcji [Kompilacja z kodu źródłowego](#build-from-source).
2. Pobierz `FishCharge-….zip` z sekcji [Releases](../../releases/latest) i kliknij dwukrotnie, aby rozpakować. Nie wybieraj „Source code”: nie ma tam gotowej aplikacji.
3. Otwórz `FishCharge.app`.
4. Za pierwszym razem macOS zablokuje aplikację, ponieważ nie jest podpisana płatnym certyfikatem Apple Developer. Kliknij **Gotowe**, a nie przycisk przenoszenia do Kosza.
5. Otwórz **Ustawienia systemowe → Prywatność i ochrona**, przewiń w dół i kliknij **Otwórz mimo to**. Wpisz hasło i potwierdź. Przycisk jest widoczny przez około godzinę od próby otwarcia aplikacji.
6. FishCharge zaproponuje instalację. Kliknij **Zainstaluj** i wpisz hasło administratora w oknie systemowym. Aplikacja skopiuje się do folderu Aplikacje, zainstaluje usługę ładowania, uruchomi się ponownie i otworzy ustawienia. W macOS 27 okno z hasłem ostrzega też, że Apple nie może zweryfikować aplikacji: powód jest ten sam co w kroku 4. Następnie zezwól na powiadomienia.
7. W ustawieniach FishCharge włącz uruchamianie przy logowaniu, a w ustawieniach baterii macOS ustaw wbudowany limit na 100%, aby oba limity nie kolidowały ze sobą.

Kroki 4 i 5 są zgodne z [instrukcją Apple](https://support.apple.com/guide/mac-help/mh40616/mac). Rób tak tylko z aplikacjami, którym ufasz: cały kod źródłowy FishCharge jest w tym repozytorium.

**Nie widać ikony na pasku menu?** Otwórz FishCharge jeszcze raz, a pojawi się okno ustawień. Ikona może być ukryta za wcięciem kamery albo, w macOS 26 i nowszych, wyłączona w **Ustawienia systemowe → Pasek menu**.

**Aktualizacja:** FishCharge 1.6 i nowsze same znajdują nowe wersje. W trybie automatycznym sprawdzają przy każdym uruchomieniu i raz dziennie i je instalują, a w ręcznym służy do tego przycisk **Sprawdź uaktualnienia…**. macOS prosi o hasło tylko wtedy, gdy zmieniła się usługa ładowania. Z wersji 1.5 lub starszej: zamknij FishCharge, pobierz nową wersję jak w kroku 2, otwórz ją i kliknij **Zainstaluj**.

**Sprawdzenie:** ustaw limit nieco poniżej bieżącego poziomu baterii i podłącz kabel. W menu powinna pojawić się informacja o zatrzymaniu ładowania.

**Odinstalowanie:** wybierz w ustawieniach **Odinstaluj FishCharge…**. Usunie to usługę i aplikację.

<a id="build-from-source"></a>
<details>
<summary><b>Kompilacja z kodu źródłowego</b></summary>

Zainstaluj narzędzia Apple poleceniem `xcode-select --install`, pobierz kod źródłowy i uruchom w jego folderze:

```bash
bash install.sh
```
</details>

## Powiadomienia w Telegramie

1. Otwórz w Telegramie [@BotFather](https://t.me/BotFather), wyślij `/newbot` i skopiuj token bota.
2. W ustawieniach FishCharge wklej token w sekcji **Telegram** i kliknij **Połącz**.
3. Telegram otworzy Twojego bota. Naciśnij **Start** w ciągu 5 minut.

Działanie sprawdzisz przyciskiem **Wyślij wiadomość testową**. Token jest przechowywany w pęku kluczy macOS na Twoim Macu. Nikomu go nie podawaj: kto go ma, może sterować botem. Po aktualizacji aplikacji macOS może zapytać o dostęp do pęku kluczy.

<a id="telegram-control"></a>
## Sterowanie z Telegrama

Jest wyłączone, dopóki go nie włączysz: połącz bota jak wyżej, a potem włącz w ustawieniach **Steruj tym Makiem z Telegrama**. Pod polem wiadomości w Telegramie pojawią się przyciski, a te same polecenia są w menu bota.

| Przycisk | Polecenie | Co robi |
|---|---|---|
| Stan | `/status` | poziom baterii i pozostały czas, źródło zasilania i ekran oraz od kiedy, blokada, pobór mocy i energia z dzisiaj, kondycja baterii, procesor, pamięć, dysk, temperatura, co blokuje uśpienie, najbardziej obciążające programy |
| Oszczędzanie: włącz, Oszczędzanie: wyłącz | `/lowpower_on`, `/lowpower_off` | przełącza tryb niskiego zużycia energii |
| Limit ładowania | `/limit` | ustawia limit albo ładuje raz do 100% |
| Zablokuj | `/lock` | blokuje ekran |
| Wyłącz ekran, Włącz ekran | `/screen_off`, `/screen_on` | wyłącza lub włącza ekran. Po wyłączeniu ekranu Mac nie zasypia jeszcze przez godzinę, żeby odbierać polecenia |
| Wyłącz Maca | `/shutdown` | prosi o potwierdzenie i daje 30 sekund na anulowanie. Jeśli jakiś program się nie zamknie, bot zaproponuje wyłączenie bez zapisywania |

- **Bezpieczeństwo.** Bot słucha tylko połączonego czatu. Skorzysta z niego też każdy, kto otworzy Twój Telegram. Stan, w tym nazwy otwartych programów, przechodzi przez serwery Telegrama.
- **Uśpienie.** Uśpiony Mac nie odpowiada, a z zamkniętą pokrywą zwykle śpi. Polecenia spóźnione o ponad 2 minuty nie są wykonywane, a bot o tym informuje. Opcja **Nie usypiaj, gdy ładowarka jest podłączona** utrzymuje Maca w zasięgu przy otwartej pokrywie.
- **Włącz ekran** nie odblokowuje Maca: hasło trzeba wpisać na nim.
- **Po wyłączeniu** nie da się włączyć Maca z Telegrama. Bot znów odpowie po zalogowaniu, jeśli FishCharge uruchamia się przy logowaniu.
- **Uaktualnienia** nie instalują się same, gdy sterowanie jest włączone: po uaktualnieniu macOS może zapytać o dostęp do tokenu bota, a do czasu odpowiedzi na Macu bot milczy. FishCharge powiadomi, gdy nowa wersja będzie gotowa.
- **Kilka Maców** wymaga osobnego bota dla każdego.
- Blokada używa wewnętrznej funkcji macOS, bo Apple nie udostępnia publicznej. Uaktualnienie macOS może ją zepsuć.

## Zużycie energii

FishCharge zapisuje, ile energii zużywa cały Mac. W ustawieniach, w sekcji **Zużycie energii**, wybierz w kalendarzu jeden dzień lub kilka dni. Przełącznik **Pokazuj w menu** dodaje sumę do menu ikony.

- **Mierzone** czujnikiem mocy Maca, gdy FishCharge działa, na baterii i na ładowarce.
- **Szacowane:** sen na baterii, na podstawie zużytego ładunku.
- **Niewliczane:** sen na ładowarce, straty zasilacza i ładowanie baterii.

Dane pozostają na Twoim Macu w pliku `~/Library/Application Support/FishCharge/energy.json` i są usuwane przy odinstalowaniu aplikacji z ustawień.

## Jak to działa

Usługa z uprawnieniami root co 5 sekund sprawdza poziom baterii i steruje kontrolerem zasilania (SMC). Aplikacja na pasku menu odpowiada za ustawienia i powiadomienia. Tryb jest wybierany automatycznie:

- **Zwykły.** Po osiągnięciu limitu ładowanie się zatrzymuje, a Mac działa z sieci. W czasie snu Mac się nie ładuje.
- **Wbudowany limit macOS.** Dla oprogramowania układowego, które blokuje bezpośrednie sterowanie ładowaniem, w macOS 26.4 lub nowszym i przy limicie od 80%. FishCharge przekazuje limit do macOS: Mac pozostaje na zasilaniu sieciowym, a limit działa też podczas snu. Jeśli poziom baterii jest powyżej limitu, macOS najpierw go obniża i w tym czasie Mac może korzystać z baterii. Ładowanie wznawia się, gdy poziom spadnie o więcej niż 5%.
- **Zasilacz.** Dla takiego oprogramowania przy limicie poniżej 80% albo gdy macOS nie przyjmie limitu. Po osiągnięciu limitu Mac przechodzi na baterię, a poniżej limitu wraca do zasilania z sieci, więc bateria wykonuje małe cykle. W czasie snu limit nie działa, ale macOS 26.4 lub nowszy zatrzymuje ładowanie na 80%. Mac z zamkniętą pokrywą i zewnętrznym monitorem może zasnąć.

## Warto wiedzieć

- FishCharge używa nieudokumentowanych kluczy SMC i prywatnego interfejsu macOS do wbudowanego limitu. Aktualizacja macOS może je zmienić i limit przestanie działać.
- Gdy FishCharge korzysta z wbudowanego limitu, zmienia też limit ładowania w ustawieniach baterii macOS. Po wyłączeniu limitu lub usunięciu aplikacji wraca wcześniejsze ustawienie.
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
