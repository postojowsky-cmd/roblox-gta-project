# Droga do wydania — v152–v153

| Zapis | Etap | SHA-256 |
|---|---|---|
| v151 | Oryginał wejściowy | `6084EC9A918CFC06804C7721A8E8CE57C85F02BA65BF24A4A3C45FAC980639AC` |
| v152 | Izolacja starszych pojazdów, katalog, zapis i garaż | `F8A321D43CF01CE794A30D85EF37891DC8AB74FC4B2518E359286FD2C69AFC9B` |
| v153 | Ekwipunek, fikcyjny rynek i cztery gotowe outfity | `72B248D7C0EB9C65F3492980A091F8B88BE8977831DE839382A59F97596D90B3` |

Mapa v153 została zapisana lokalnie i zamknięta w trybie Play. Edycja pozostała otwarta w Studio. Testy używały lokalnych sesji i adaptera pamięciowego. Przed zapisem potwierdzono `PlaceId=0`, `GameId=0` i brak tymczasowych skryptów testowych. Gałąź `feature/saab-ground-placement` wskazuje `831b743`. Zmiany pozostają lokalne.

## Audyt starszych pojazdów

W v151 w Play było 27 aktywnych skryptów obsługujących komunikację serwerową. Sprawdzone grupy to szablon A-Chassis 1.7.2 (3), starszy Saab (1), Mercedes-AMG (3), Porsche GT3 RS (6) i siedem pozostałych aut testowych Car1–Car4 i Car6–Car8 (14). Część kontrolerów uruchamiała się dopiero po inicjalizacji starszego pakietu. Analiza objęła 214 Script, LocalScript i ModuleScript w tych 11 rootach, a także 27 samych obiektów komunikacji sieciowej. Nie znaleziono w źródłach tych grup jawnych wywołań `loadstring`, `HttpService`, `LoadAsset` ani liczbowego `require(...)`. To przegląd wskaźników w kodzie lokalnym, bez uruchamiania nieznanych zależności.

Całe oryginały z zachowanymi sterownikami, częściami i położeniem przeniesiono do `ServerStorage.LegacyVehicleArchive152`. Ich odpowiedniki na mapie pozostają statycznymi wystawami bez kodu i obiektów sieciowych oraz z wyłączonymi 18 fotelami. Modele wystawowe salonu już były pozbawione kodu. W Play po zmianie naliczono **0 aktywnych nasłuchów sieciowych w Workspace** z badanych pakietów. Aktywny Saab z `CityHeistVehicles` jest osobnym szablonem. Zakup za 45 000 $, wyjęcie, wejście F i jazda na drogę przechodziły po izolacji. Zakończenie życia postaci nadal usuwa wypuszczone auto.

## Kod i funkcje

- `VehicleCatalog`, `CityGarageSpawn` i `VehiclePurchaseController` współdzielą serwerową konfigurację dostępnego Saaba. Pozostałe auta wymagają adaptacji fizyki i jazdy próbnej.
- `ProfileLease` i `CityHeistDataStore` używają tej samej logiki blokady z adapterem Roblox lub ze sztucznym magazynem testowym. `InventoryState` dodaje dwa fikcyjne towary, reputację i licznik transakcji do jednego profilu.
- `BankRobberyController` blokuje drugi aktywny napad tego samego gracza i weryfikuje tożsamość postaci w trakcie odliczania. `BankPursuitDelay` unieważnia odroczony pościg po usunięciu postaci. `WantedSystem` obsługuje odrębne zgłoszenie kolekcjonera.
- `MarketCatalog`, `CityMarket` i `CityMarketClient` obsługują dostawcę, wędrującego kolekcjonera, limit ośmiu sztuk, ofertę z ceną serwerową, reputację i konfiskatę. `CharacterEntry`, `CityHeistEntryClient` i `CityHeistHUD` podpinają panel i punkt składu na mapie.
- `CharacterCatalog`, `CityWardrobe` i `CityWardrobeClient` dodają Urban Streetwear, Black Streetwear, Sportswear oraz Luxury Casual. Trzy zestawy można założyć z ubraniami startowymi, a Luxury Casual wymaga kurtki zakupionej w grze.

## Wyniki

| Próba | Status | Wynik |
|---|---|---|
| G07, dwóch klientów | PASS diagnostyczny | Dwa auta z różnymi właścicielami na różnych stanowiskach. Wyjście jednego klienta usunęło jego samochód. Drugie auto pozostało. Salda i wygląd były niezależne. |
| Banki 1 i 2, dwóch klientów | PASS diagnostyczny | Napady zachodziły równocześnie. Pierwszy klient otrzymał 3 636 $ i Wanted 3. Śmierć drugiego anulowała jego wypłatę, przy saldzie 5 000 $ i Wanted 0 w odczycie testowym. |
| DataStore, adapter | PASS diagnostyczny | Wymuszone błędy odczytu i zapisu zachowały poprzedni rekord. Odczyt V1, zapis V2, ponowny odczyt, konflikt blokady i odrzucenie starego zapisu po przejęciu profilu zostały sprawdzone. |
| Trasa do składu, zakup, ekwipunek, sprzedaż | PASS | W Play bez teleportacji od spawnu do dostawcy. 5 000 → 4 870 → 5 080 $. Jedna sprzedana sztuka, +1 reputacji. |
| Blokada drugiego towaru i konfiskata | PASS | Drugi towar przy reputacji 0 został odrzucony. Osobny test zatrzymania usunął kupiony moduł, przy zachowanym saldzie 4 870 $. |
| Kolekcjoner, równoczesne oferty | PASS diagnostyczny | Dwóch klientów kupiło po sztuce. Jedna sprzedaż, druga oferta otrzymała komunikat o przerwie. Łącznie 9 950 $ i jedna pozostała sztuka, bez duplikacji. |
| Cztery gotowe outfity | PASS | Trzy startowe założone w UI. Luxury Casual zwrócił komunikat o brakującym ubraniu, po zakupie kurtki za 475 $ można go było założyć. |
| Zapis produkcyjny, urządzenia fizyczne | BLOCKED | Potrzebne osobne zamknięte doświadczenie i sprzęt testowy. |

Próby dwóch klientów w StudioTestService użyły normalnych interfejsów klienta albo serwerowej diagnostyki z rzeczywistymi klientami. Pozycje i dane przygotowano w pamięci na potrzeby prób. Nie były to trzy pełne scenariusze bez przygotowania stanu. Do pełnego QA pozostają cała ścieżka legalna z zakupem ubrania i pełny scenariusz rynku z naturalnym zgłoszeniem, policyjnym pościgiem i powrotem do gry. Sprawdzono dotychczasowe trzy banki. Żaden nowy bank ani rodzaj napadu nie powstał.

## Następny etap

Zacząć od kopii v153. W zamkniętym środowisku zweryfikować trwały profil, konflikt sesji oraz utrwalenie jednorazowych nagród i zakupów. W dwóch klientach przejść wspólnie tę samą ulicę od otwarcia garażu do doprowadzenia pościgu do końca. Zweryfikować prawa do samochodów, a potem przygotować drugi działający szablon. Piesi poza pilotażem, ruch uliczny, odrębne misje rynku, katalog 60–100 ubrań i pełne 12 zestawów pozostają poza v153.

[QA](QA_FINAL_REPORT.md) · [Lista wydania](RELEASE_CHECKLIST.md) · [Rynek](BLACK_MARKET_SYSTEM.md) · [Benchmark](BENCHMARK_CITY_HEIST.md#v153--pilotaż-npc)
