# Co nowego

## 1.19.1
- Ręczne otwarcie FishCharge zawsze pokazuje okno: propozycję instalacji albo ustawienia. Wcześniej, gdy ikony nie było widać na pasku menu, wyglądało to tak, jakby aplikacja się nie uruchomiła.
- Pierwsze uruchomienie nie czeka już na usługę ikon macOS. Gdy ta usługa nie odpowiadała, nie było widać ani okna, ani ikony.
- Okno instalacji zostaje na ekranie, dopóki macOS pyta o hasło, a po anulowaniu można spróbować ponownie.
- Gdy na pasku menu brakuje miejsca na ikonę albo jest ona wyłączona w ustawieniach macOS 26, ustawienia FishCharge podpowiadają, co zrobić.
- W trybie automatycznym FishCharge sprawdza uaktualnienia także przy każdym uruchomieniu, a nie tylko raz dziennie. Dopóki okno ustawień jest otwarte, instalacja czeka.
- W ustawieniach działają skróty ⌘V, ⌘C, ⌘A i ⌘W, więc token Telegrama można wkleić z klawiatury.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: pierwsze uruchomienie i podpowiedź o ikonie.

## 1.18.3
- Klasyczna ikona: błyskawica zamiast wtyczki. Widać ją, gdy ładowarka jest podłączona, a gdy bateria osiągnie limit (lub 100%, jeśli limit jest wyłączony), zmienia kolor na zielony.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: zielona błyskawica.

## 1.18.2
- Nowa sekcja „Zużycie energii” w ustawieniach: FishCharge zapisuje, ile energii zużywa cały Mac. W kalendarzu można wybrać jeden dzień lub kilka dni, domyślnie dzisiaj.
- Sumę za wybrany okres można pokazać w menu, pod stanem ładowania.
- Liczone, gdy FishCharge działa, na baterii i na ładowarce. Sen na baterii jest szacowany na podstawie zużytego ładunku. Sen na ładowarce, straty zasilacza i ładowanie baterii nie są wliczane.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: odczyty czujnika mocy i szacunek snu.

## 1.18.1
- Powiadomienia w Telegramie przez własnego bota, konfiguracja w ustawieniach. Token bota jest przechowywany w pęku kluczy macOS.
- Klasyczna ikona ma teraz kolory macOS: zwykle biała lub czarna, żółta w trybie niskiego zużycia energii, czerwona, gdy macOS zgłasza niski poziom baterii. Gdy ładowarka jest podłączona, ale ładowanie jest zatrzymane, zamiast błyskawicy widać wtyczkę.
- Na baterii menu pokazuje limit ładowania zamiast „Ładowanie do 80%”.
- Rybka na ikonie aplikacji teraz się uśmiecha.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: wiadomości w Telegramie, kolor czerwony i wtyczka.

## 1.6
- Uaktualnienia z GitHuba: automatycznie raz dziennie albo ręcznie, przyciskiem. Tryb wybiera się w ustawieniach. Pobrane archiwum jest sprawdzane przed instalacją, a hasło jest potrzebne tylko wtedy, gdy zmieniła się usługa ładowania.
- „Ustawienia…” są teraz na dole menu ikony, tuż nad „Zakończ”.
- Klasyczna ikona bez rybki, przełącznik w ustawieniach: na baterii same cyfry, po podłączeniu ładowarki cyfry i błyskawica, kolory jak w macOS.
- Cyfry leżą na tej samej linii pikseli co na baterii macOS i mają tę samą grubość; pusta część baterii jest jaśniejsza.
- Limit ładowania sprawdzono na prawdziwym MacBooku: ładowanie zatrzymało się na 80%, także przy wbudowanym limicie macOS ustawionym na 85%.
- Automatyczne uaktualnienie bez hasła sprawdzono na Macu kompilującym w GitHubie. Jeszcze niepotwierdzone: uaktualnienie wymagające hasła oraz uaktualnienie na prawdziwym MacBooku.

## 1.5
- Instalacja bez Terminala: aplikacja sama instaluje i aktualizuje usługę ładowania, a macOS prosi o hasło we własnym oknie.
- Odinstalowanie z poziomu ustawień.
- Sprawdzone na prawdziwym MacBooku: wersja 1.5 działa, a limit ładowania działał w poprzednich wersjach.

## 1.4
- Ikona na pasku menu ma teraz rozmiar, zaokrąglenia i czcionkę jak bateria macOS, bez obramowania. Rybka i cyfry są wyśrodkowane.

## 1.3
- Wybór języka w ustawieniach: angielski, polski, hiszpański, japoński lub rosyjski. Do pierwszego wyboru używany jest język systemu, a jeśli nie ma go na liście, angielski.
- Skrypty instalacji i odinstalowania wyświetlają komunikaty po rosyjsku, jeśli to język systemu, a w pozostałych przypadkach po angielsku.

## 1.2
- Ikona na pasku menu ma stały rozmiar. Poziom baterii jest pokazany cyframi, bez znaku %.
- Rybka jest czerwona, gdy ładowarka jest podłączona, i czarna przy pracy z baterii.

## 1.1
- Nowa ikona: pionowa rybka i poziom naładowania wewnątrz baterii. Bateria jest żółta, gdy tryb niskiego zużycia energii jest włączony, i zielona, gdy jest wyłączony.
- Numer wersji w ustawieniach.

## 1.0
- Pierwsza wersja: limit ładowania, powiadomienia, tryb niskiego zużycia energii i uruchamianie przy logowaniu.
