# City Heist Drive Escape

Rozwijaj istniejącą, autorską grę Roblox z otwartym miastem, pojazdami, ekonomią, napadami, pościgami i więzieniem. Zachowuj własną tożsamość projektu oraz istniejącą zabudowę, modele i tekstury PBR. Dobieraj materiały, oświetlenie i geometrię do otoczenia. Unikaj zastępowania gotowych modeli prostą geometrią zastępczą.

## Mapa i repozytorium

- Mapa robocza to `City Heist Drive Escape v147.rbxl`. Wcześniejsze wersje są kopiami odniesienia. Przed działaniem sprawdź nazwę pliku i tryb sesji przez Roblox Studio MCP.
- `cityheist.project.json` mapuje `src/cityheist` do `ServerScriptService.CityHeistRojo`. `default.project.json` opisuje osobne mapowanie `src/server`, `src/client` i `src/shared`. Przed synchronizacją ustal, który skrypt faktycznie działa w otwartym miejscu i gdzie jest jego źródło.
- Starsze generatory tworzyły świat w Play. v143 ma główne gałęzie mapy już w Edit. Sprawdź stan generatorów i obecność zapisanej geometrii przed odtwarzaniem miasta.
- Przed edycją sprawdź lokalne zmiany w Git oraz drzewo obiektów i skrypty w Studio. Pracuj bezpośrednio przez MCP i repozytorium, z wąskim zakresem zmian.

## Zmiany i testy

- Zapis miejsca oraz publikacja wymagają zgody właściciela. Zachowuj kopie zapasowe. Masowe lub destrukcyjne zmiany wymagają zatwierdzenia.
- Testuj każdą zmianę na właściwej wersji mapy. Przy zmianach wizualnych porównuj zrzuty z tej samej kamery. Przy optymalizacji porównuj czasy klatek, pamięć oraz zachowanie streamingu podczas jazdy.
- Przed testami Play, które uruchomią zapis postępów, potwierdź izolację danych testowych.
- Od v144 `ServerScriptService.CityHeistDataStore` kończy działanie w Studio przed otwarciem magazynu. Podczas testów postęp jest przechowywany w pamięci sesji. Zapis między sesjami wymaga osobnego, odizolowanego środowiska.
- Aktywne garaże v147 to G01, G03, G04, G06, G07 i G08 pod `Workspace.CityBlockout.CityGarages`. G02 i G05 są w `ServerStorage.CityHeistGarageRecovery145`. Przed wdrożeniem sprawdzaj wysokość gruntu promieniem znad terenu, obrys placu, położenie terminala oraz przejazd od preferowanego slotu do jezdni.
- Do porównań wydajności używaj [stałych punktów benchmarku](docs/BENCHMARK_CITY_HEIST.md).
- Dokumentuj zmiany, wyniki testów i decyzje w `docs/SESSION_RRRR-MM-DD.md`. [Audyt v143 i priorytety](docs/SESSION_2026-12-03.md)
- Przed następną rundą zmian utwórz v148 z zapisanej v147. Lista testów, znanych ograniczeń i pierwszych lokalizacji jest w [punkcie wznowienia](docs/SESSION_2026-12-03.md#podsumowanie-dnia-i-punkt-wznowienia).
- CityHeistAgent v2.0 pozostaje w miejscu do zakończenia testów zastąpienia go przez MCP.
