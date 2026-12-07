# Droga do wydania — v149–v151

## Zapis lokalny i kod

Punktem wyjścia była v148 z gałęzi `feature/saab-ground-placement`, HEAD `831b743`. Weryfikacja sumy po pracy potwierdziła zachowanie v148. Każdy etap ma osobny plik. Studio zakończyło w Edit na v151. Kod jest w lokalnym drzewie Git. Brak nowego commita, git push oraz publikacji.

| Zapis | Etap | SHA-256 |
|---|---|---|
| v148 | Wejściowa kopia garaży | `4D70C1C21DAE58EDFB82A10B063ECB2A976D227A5F711925419066FC2A6AB67A` |
| v149 | Menu, kreator i wejście gracza | `D56E146BEFD5309702FA95DF69E213953C3F163326A4571E88D78F05B00AB904` |
| v150 | Kurier, HUD, mapa, salon i blokady sesji | `6939C91CAE91BE3A725D2FC4E664AA7AAACED716DFB110699E859A805A9260B4` |
| v151 | Sklep odzieżowy, garderoba, ochrona kroku pracy więziennej | `6084EC9A918CFC06804C7721A8E8CE57C85F02BA65BF24A4A3C45FAC980639AC` |

- W `src/cityheist` wdrożono `CharacterCatalog`, `CharacterEntry`, `CityHeistEntryClient`, `CityHeistDataStore`, `StarterDelivery`, `CityHeistHUD`, `VehiclePurchaseController`, `VehicleShowroomGUI`, `CityWardrobe`, `CityWardrobeClient` i `PrisonJobsService`. `CityGarageSpawn` usuwa aktywne auto także przy usuwaniu postaci. W mapie te same źródła znajdują się w `ServerScriptService.CityHeistRojo`.
- `AdminFlyNoclip` w Studio kolidował z wejściem F. Wyłączony skrypt i niesprawny testowy `Car5` przeniesiono do `ServerStorage.CityHeistDevelopmentRecovery`. Dawny `WantedHUD` wyłączono, a komunikaty banku, więzienia i pozostałe istniejące mechaniki nadal działają.
- Ekonomia utrzymuje saldo startowe 5 000 $ i cenę Saaba 45 000 $. Jednorazowa premia 40 000 $ za pełne pierwsze zlecenie daje ścieżkę do kupna auta bez grindu. Powtórne zlecenie płaci 1 800 $ po czasie odnowienia. Wpływ premii na dłuższą ekonomię pozostaje do sprawdzenia.
- v151 zawiera jeden salon z działającą sprzedażą Saaba, sześć garaży, jeden sklep odzieżowy i jeden punkt garderoby. Dostępnych jest pięć zasobów odzieży, cztery palety wyglądu oraz trzy zapisy własnych outfitów. Kurier i garderoba wykorzystują istniejącą nawierzchnię i elewacje.

## QA i bezpieczeństwo

Pełna trasa v150 w kliencie przebiegła od menu przez stworzenie R15, dostawy, zakup, G07, jazdę do Banku 3, wejście do skarbca, napad, zatrzymanie i powrót z więzienia, bez teleportacji między etapami i bez testowych środków. v151 zweryfikowała osobno sklep, garderobę, odtworzenie ubrania po śmierci, „Kontynuuj” z przygotowanym profilem w pamięci, sześć terminali i pracę Cleaning w teście diagnostycznym. Dwie sesje klienckie v150 potwierdziły brak przedwczesnego spawnu, różny wygląd i niezależne saldo. Diagnostyka dwóch klientów użyła zautomatyzowanego zgłoszenia profilu. Tymczasowe skrypty i dane tej próby usunięto.

Wstępny audyt obejmował kluczowe interfejsy serwerowe sklepu, salonu, garderoby, garażu, kreatora i pracy więziennej. Kroki pracy sprawdzają teraz zdrowie, dystans, bieżącą odsiadkę i czas między krokami. W roboczym Workspace nadal występują aktywne nasłuchy sieciowe starszych modeli i pakietów pojazdów. Zidentyfikowano również 25 odwołań do niedostępnego dźwięku 201887209 w runtime. Przegląd i ewentualna izolacja modeli wymagają ustalenia roli każdej kopii.

## Punkt wznowienia

Otworzyć zapisaną v151 i wykonać kopię przed zmianami. Zacząć od spisu i izolacji aktywnych skryptów testowych pojazdów oraz dwóch równoczesnych graczy w garażu i banku. W oddzielnym miejscu testowym sprawdzić wczytanie, rozłączenie i konflikt sesji po zgodzie na utworzenie środowiska. W dalszej kolejności domknąć pozostałe testy banków, sprzętu, licencji i profili wydajności. v151 jest wersją deweloperską. RC1 pozostaje otwarte.

[QA](QA_FINAL_REPORT.md) · [Benchmark](BENCHMARK_CITY_HEIST.md#v151--próbki-diagnostyczne) · [Lista wydania](RELEASE_CHECKLIST.md) · [Znane problemy](KNOWN_ISSUES.md)
