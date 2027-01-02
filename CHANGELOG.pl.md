# Co nowego

## 1.21.2
- FishCharge może zastąpić ikonę baterii macOS. Włącz w ustawieniach, w sekcji Ogólne, **Zastąp ikonę baterii macOS**; domyślnie opcja jest wyłączona.
- macOS ukrywa własną ikonę baterii, a ikona FishCharge staje tuż obok Centrum sterowania. Wraca na to miejsce przy każdym uruchomieniu.
- Po zamknięciu FishCharge lub wyłączeniu tej opcji ikona macOS wraca. W macOS 26 zostaje też wtedy, gdy ikona FishCharge jest wyłączona w Ustawienia systemowe → Pasek menu.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: sprawdzono na Macach GitHuba z macOS 15, 26 i 27 i z symulowaną baterią.

## 1.21.1
- Na Macach, których oprogramowanie układowe nie pozwala już aplikacjom zatrzymać ładowania, Mac po osiągnięciu limitu pozostaje teraz na zasilaniu sieciowym. Wcześniej przechodził na baterię mimo podłączonej ładowarki i zaczynał ładować ponownie przy około 75%.
- FishCharge używa do tego wbudowanego limitu macOS: macOS 26.4 lub nowszy, limity od 80 do 100%. Działa on także podczas snu.
- Jeśli poziom baterii jest powyżej limitu, macOS najpierw obniża go do limitu i w tym czasie Mac może korzystać z baterii.
- Przy limicie poniżej 80% takie Maki nadal przechodzą na baterię, bo macOS nie przyjmuje niższego limitu. Wyjaśniają to ustawienia. Podczas snu ładowanie zatrzymuje się teraz na 80%.
- Po wyłączeniu limitu lub usunięciu FishCharge wraca wcześniejszy limit ładowania z ustawień macOS.
- Pozostałe Maki działają tak jak wcześniej.
- Zmieniła się usługa ładowania, więc przy tym uaktualnieniu macOS raz poprosi o hasło administratora.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: wbudowany limit przy prawdziwej baterii.

## 1.20.1
- Sterowanie Makiem z Telegrama przez własnego bota. Włącza się je w ustawieniach, w sekcji Telegram; domyślnie jest wyłączone.
- Polecenia: stan komputera, włączanie i wyłączanie trybu niskiego zużycia energii, limit ładowania, jednorazowe ładowanie do 100%, blokada, wyłączanie i włączanie ekranu, wyłączenie Maca.
- Wyłączenie wymaga potwierdzenia i daje 30 sekund na anulowanie. Jeśli program nie zamknie się z powodu niezapisanego dokumentu, bot zaproponuje wyłączenie bez zapisywania.
- Polecenia wysłane, gdy Mac spał, nie są wykonywane, jeśli spóźniły się o ponad 2 minuty.
- Po poleceniu wyłączenia ekranu Mac nie zasypia jeszcze przez godzinę. Osobna opcja nie pozwala mu zasnąć, gdy ładowarka jest podłączona.
- Gdy sterowanie jest włączone, nowe wersje czekają, aż je zainstalujesz: po uaktualnieniu macOS może zapytać o dostęp do tokenu bota, a do czasu odpowiedzi bot milczy.
- Zmieniła się usługa ładowania, więc przy tym uaktualnieniu macOS raz poprosi o hasło administratora.
- Jeszcze niepotwierdzone na prawdziwym MacBooku: polecenia przy prawdziwej baterii i z prawdziwym botem Telegrama.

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
