# City Heist: Drive & Escape — plan rozwoju

## Droga do wydania — v153

Starsze sterowniki aut są odizolowane. Sprawdzono dwuklientowe przypadki garażu, dwóch banków i konfliktu ofert kolekcjonera. Działa pilotaż rynku dwóch fikcyjnych towarów, ekwipunek i cztery gotowe outfity. Kolejne bramki wydania to zamknięta próba trwałego zapisu, zachowanie policji podczas pełnego wspólnego pościgu, sprzęt i prawa do zasobów. [Dziennik v152–v153](docs/SESSION_2026-12-07_PHASE_II.md)

## Droga do wydania — v151

Wersja deweloperska zawiera menu, kreator R15, pierwsze zlecenie, mapę, HUD, salon, sklep odzieżowy i garderobę. Pętla od wejścia przez zakup i napad do zakończenia kary przeszła próbę na v150. W v151 sprawdzono garderobę i ponownie wszystkie sześć terminali.

Priorytet to audyt starszych kontrolerów pojazdów, test trwałego zapisu w odizolowanym miejscu oraz pełna rozgrywka dwóch graczy. Kolejne wymagania wydania to testy urządzeń, prawa do zasobów i domknięcie pozostałych scenariuszy QA. [Dziennik v149–v151](docs/SESSION_2026-12-07_PHASE_A.md) · [Bramki wydania](docs/RELEASE_CHECKLIST.md)

## Sesja 05 — v148

Sześć aktywnych terminali otwiera garaż w Play. Sprawdzono zakup w salonie oraz pełną pętlę wyjęcia, jazdy, zwrotu, ponownego wyjęcia i blokady duplikacji w G06 i G07. Pozostaje próba fizycznym kontrolerem i na telefonie. [Dziennik sesji 05](docs/SESSION_2026-12-07.md)

## Priorytety po sesji 04 — v147

1. Rozwinąć partery przy północnym skrzyżowaniu Downtown i uporządkować ciąg krawężników. Sprawdzić drzwi i przejścia pod kątem docelowych interakcji.
2. Rozszerzyć pieszy dostęp do parku, dopracować dojazd do wschodniego parkingu oraz oddzielić przyległe przestrzenie pojazdów i pieszych.
3. Przy tylnym tarasie rezydencji zmierzyć ciągłą przerwę między murem i stokiem. Poprowadzić eksperyment na kopii bez zmiany zaakceptowanego przejazdu.
4. Powtórzyć benchmark v147 z tą samą kamerą, poziomem grafiki i potwierdzonym fokusem. Oddzielić koszt geometrii od limitu klatek.

[Wyniki sesji 04](docs/SESSION_2026-12-03.md#sesja-04--v147) · [Punkt wznowienia na v148](docs/SESSION_2026-12-03.md#podsumowanie-dnia-i-punkt-wznowienia)

## Priorytety po sesji 03 — v146

1. Znaleźć dwa przygotowane place 90 × 80 studów dla G02 i G05 lub zaprojektować ich dopasowanie do mniejszych działek z zachowaniem wymiarów stanowisk. Przejechać także cztery nowo uruchomione zjazdy.
2. Rozszerzyć przebudowę Downtown od narożnika CityPrefab_06_C do sąsiednich parterów i dojść do pasów. Kolejne miejsca opisano w dzienniku sesji 03.
3. Przeprowadzić pomiar tej samej kamery z fokusem i bez fokusu, zebrać ślad MicroProfilera i czas GPU. Profilować osobno siatki lasu oraz materiały, cienie i oświetlenie rezydencji.

[Wyniki sesji 03](docs/SESSION_2026-12-03.md#sesja-03--v146)

## Priorytety po sesji 02 — v145

1. Przejechać pełną trasę od G04 do banku i z powrotem. Zweryfikować skręty i wyjazd G06 oraz rozmieścić pozostałe garaże po przygotowaniu dojazdów.
2. Przetestować pełną pętlę na dwóch klientach, w tym równoczesne żądania pojazdu, pościg i powrót z więzienia.
3. Powtórzyć [benchmark](docs/BENCHMARK_CITY_HEIST.md) na aktywnym kliencie. Zacząć profilowanie od lasu, panoramy centrum i rezydencji. Wykonać osobną próbkę z czynną policją i strażnikami.
4. Sprawdzić ciągłość wyjazdów, północnego skrzyżowania i ścieżki pod tarasem także z przeciwnych kierunków.

[Wyniki sesji 02](docs/SESSION_2026-12-03.md#sesja-02--v145)

## Priorytety po sesji 01 — v144

1. Przywrócić normalny przepływ garażu, odzyskując zgodne terminale, sloty i szablon Saaba z wcześniejszej wersji. Potwierdzić zakup, wyjęcie, prowadzenie i schowanie samochodu.
2. Sprawdzić na dwóch klientach pościg, areszt, odsiadkę i powrót do gry. Sprawdzić zapis w odizolowanym środowisku testowym.
3. Powtórzyć pomiar klienta poza wspólnym procesem testowym, na trasach przez centrum, przedmieścia, rezydencję i las. Szukać kosztu cieni, kolizji oraz doczytywania poszczególnych sektorów.
4. Zacząć korekty wizualne od oznakowania jednego centralnego skrzyżowania i styku drogi ze skarpą. Zachować istniejące prefabrykaty i porównać zrzuty z tych samych kamer.

[Wyniki sesji 01](docs/SESSION_2026-12-03.md#sesja-01--stabilizacja-v144)

## Priorytet (23.11.2026)
**Najpierw ukończyć ogólne systemy i zawartość gry (grywalny MVP), później dopracowywać mechaniki, animacje, pojazdy i grafikę.** Nie zaczynać teraz prac nad zamkami aut, światłami, paliwem ani detalami HUD pojazdu.

## Potwierdzone działające podstawy
- Mapa CityBlockout i 8 garaży — istnieją, mapa wymaga rozbudowy.
- Salon i zakup Saaba 9-3 Turbo X, zapamiętywanie własności — działają.
- Saab_9_3_Turbo_X_Ready: jazda i spawn w garażu — działają.
- Garaż: WYCIĄGNIJ i SCHOWAJ — oba działają (użytkownik potwierdził).
- Stabilny kod garaży na gałęzi feature/saab-ground-placement, commit 8a130cd.
- Nie modyfikować działającej fizyki Saaba i CityGarageCentralClient V8 bez potrzeby.

## Kolejność dalszych prac
1. Uporządkować i rozbudować mapę: dzielnice, drogi, podstawowe punkty orientacyjne.
2. Ukończyć podstawową zawartość świata: budynki, banki, sklepy, miejsca interakcji.
3. Dokończyć podstawowy przebieg napadu na bank: wejście, interakcja, nagroda, cooldown.
4. Dokończyć system Wanted i podstawową reakcję policji NPC / pościg.
5. Uzupełnić ekonomię i proste zadania/sposoby zarabiania.
6. Podstawowe menu/HUD i przepływ gracza między salonem, garażem, napadem i policją.
7. Test całej pętli rozgrywki i naprawa błędów blokujących.
8. Dopiero po MVP: zamki pojazdów (L), światła (H), prędkościomierz, paliwo/tankowanie, animacje, koła, wygląd, optymalizacja, dalsze auta.

## Zasady realizacji
- Każdy etap ma mieć minimalną działającą wersję, bez perfekcjonizmu.
- Małe zmiany na GitHubie, git pull + Rojo, test w Studio, dopiero potem kolejny etap.
- Zachowywać działające funkcje, robić bezpieczne punkty powrotu.
- Nie wracać teraz do więzienia (wcześniej odłożone).
- Kolejny krok: ocena obecnego stanu mapy i banków, a następnie wybór pierwszego brakującego elementu MVP.

## Test 23.11.2026 — napad MVP
- Uzytkownik potwierdzil: po 30 sekundach napadu otrzymuje pieniadze; policja pojawia sie dopiero po wyplacie.
- BankPursuitDelay.server.lua dziala w Studio; etap napadow MVP zaliczony.
- Kolejny priorytet: sklepy i podstawowe interakcje / ekonomia, bez dopracowywania policji.

## Sklepy i rozmieszczenie miasta — 23.11.2026
- Sklepy MVP v1 dodane na GitHubie: Shop_1–Shop_4, terminale, menu, przekaska (+20 HP za 75 Money), apteczka (+75 HP za 250 Money). Czeka na test uzytkownika.
- W przyszlym etapie mapy rozstawic banki, sklepy, komisariaty i inne lokacje w roznych dzielnicach; unikac banku obok banku. Nie przesuwac teraz budynkow bez audytu drog i wejsc.

## Sesja 07.12.2026 - v154

- Przywrocono deweloperski Fly + Noclip.
- LocalScript przeniesiono do StarterPlayerScripts.
- Klawisz aktywacji: N.
- Noclip dziala wylacznie w Roblox Studio.
- Dzialanie potwierdzone recznie przez uzytkownika.
- Aktualna mapa: City Heist Drive Escape v154.rbxl.
- RC1 pozostaje wstrzymany.

## Plan v155 i kolejnych etapów

- Dodać pierwsze auto po testach zakupu, prowadzenia i pełnej pętli garażu. Drugie auto przeprowadzić przez te same testy. Sprawdzić prawa do modeli, materiałów i tekstur przed udostępnieniem gry. [Punkt wznowienia v155](docs/SESSION_2026-12-09.md)
- Zaplanować fikcyjny system pistoletów inspirowany GTA V z własnymi lub licencjonowanymi zasobami oraz handlarzami bronią NPC.
- Zaplanować tryb strzelania FPS z odrzutem, hitmarkerem, killmarkerem i killfeedem oraz PvP z serwerową walidacją trafień.
- Rozbudować miasto o góry i drogi między regionami oraz o autorski region pustynny inspirowany Sandy Shores.
- Zaplanować organizacje graczy oraz przejmowanie, obronę i kontrolowanie stref.

### Etapy po v155

- **Pojazdy.** Rozszerzyć katalog i klasy pojazdów, garaże oraz salony. Zaplanować warsztaty, tuning mechaniczny i wizualny, stacje paliw, uszkodzenia, wyścigi uliczne i kradzież aut jako mechanikę rozgrywki.
- **NPC i ruch.** Dodać zróżnicowanych przechodniów z zajęciami i reakcjami na zdarzenia. Wprowadzić pojazdy AI respektujące sygnalizację. Rozwinąć policję, legalne i nielegalne aktywności oraz czarny rynek fikcyjnych towarów.
- **Postacie i ubrania.** Rozwinąć kreator oraz sklep, zapisywanie własnych zestawów, minimum 12 stylizacji i docelowo 60–100 zweryfikowanych elementów, w tym fryzury, akcesoria, buty, spodnie i kurtki.
- **Fikcyjne PvP.** Zaplanować warianty pistoletów klasyczny, vintage, bojowy i ciężki z własnymi lub licencjonowanymi zasobami. Przewidzieć handlarzy NPC, przedmioty do znalezienia, zakup amunicji, ekwipunek, animacje dobywania, odkładania, celowania i przeładowania, statystyki, dźwięk i efekty zgodne z Roblox, zdrowie, kamizelki i zabezpieczenia rozgrywki.
- **Góry.** Poprowadzić główną drogę z miasta przez serpentyny i przełęcze, z opcjonalnymi tunelami. Dodać drogi boczne i terenowe, lasy, skały, punkty widokowe, budynki i stacje paliw. Uwzględnić ciągłość jazdy, StreamingEnabled, pamięć i wydajność odległych regionów.
- **Pustynia.** Zaprojektować własne miasteczko z przyczepami, domami, warsztatami, magazynami, pustostanami i lotniskiem. Zaplanować asfalt, szuter, off-road, kryjówki, handlarzy, sklepy, garaże, aktywności i obszary PvP.
- **Organizacje.** Zaplanować zakładanie grup, nazwę i kolor, zaproszenia, liderów, role, uprawnienia, kryjówki i wspólny magazyn. Dodać strefy na mapie, przejmowanie, obronę, ranking i nagrody, z cooldownami, zabezpieczeniem przed farmieniem i kontami alternatywnymi oraz ochroną nowych graczy i bezpiecznymi strefami. Pustynia ma być głównym obszarem rywalizacji, a miasto centrum ekonomii.
- **Finalizacja.** Zweryfikować trwały DataStore prywatnie, multiplayer, bezpieczeństwo, FPS, pamięć, telefon i kontroler. Sprawdzić prawa do zasobów i zgodność z zasadami Roblox, przeprowadzić zamknięte testy i przygotować RC1.
