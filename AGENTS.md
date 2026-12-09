# City Heist Drive Escape

Rozwijaj istniejÄ…cÄ…, autorskÄ… grÄ™ Roblox z otwartym miastem, pojazdami, ekonomiÄ…, napadami, poĹ›cigami i wiÄ™zieniem. Zachowuj wĹ‚asnÄ… toĹĽsamoĹ›Ä‡ projektu oraz istniejÄ…cÄ… zabudowÄ™, modele i tekstury PBR. Dobieraj materiaĹ‚y, oĹ›wietlenie i geometriÄ™ do otoczenia. Unikaj zastÄ™powania gotowych modeli prostÄ… geometriÄ… zastÄ™pczÄ….

## Mapa i repozytorium

- Aktualny zapis deweloperski to `City Heist Drive Escape v154.rbxl`. WczeĹ›niejsze wersje sÄ… kopiami odniesienia. Przed dziaĹ‚aniem sprawdĹş nazwÄ™ pliku i tryb sesji przez Roblox Studio MCP.
- `cityheist.project.json` mapuje `src/cityheist` do `ServerScriptService.CityHeistRojo`. `default.project.json` opisuje osobne mapowanie `src/server`, `src/client` i `src/shared`. Przed synchronizacjÄ… ustal, ktĂłry skrypt faktycznie dziaĹ‚a w otwartym miejscu i gdzie jest jego ĹşrĂłdĹ‚o.
- Starsze generatory tworzyĹ‚y Ĺ›wiat w Play. v143 ma gĹ‚Ăłwne gaĹ‚Ä™zie mapy juĹĽ w Edit. SprawdĹş stan generatorĂłw i obecnoĹ›Ä‡ zapisanej geometrii przed odtwarzaniem miasta.
- Przed edycjÄ… sprawdĹş lokalne zmiany w Git oraz drzewo obiektĂłw i skrypty w Studio. Pracuj bezpoĹ›rednio przez MCP i repozytorium, z wÄ…skim zakresem zmian.

## Zmiany i testy

- Zapis miejsca oraz publikacja wymagajÄ… zgody wĹ‚aĹ›ciciela. Zachowuj kopie zapasowe. Masowe lub destrukcyjne zmiany wymagajÄ… zatwierdzenia.
- Testuj kaĹĽdÄ… zmianÄ™ na wĹ‚aĹ›ciwej wersji mapy. Przy zmianach wizualnych porĂłwnuj zrzuty z tej samej kamery. Przy optymalizacji porĂłwnuj czasy klatek, pamiÄ™Ä‡ oraz zachowanie streamingu podczas jazdy.
- Przed testami Play, ktĂłre uruchomiÄ… zapis postÄ™pĂłw, potwierdĹş izolacjÄ™ danych testowych.
- `ServerScriptService.CityHeistRojo.CityHeistDataStore` w Studio oznacza profil jako gotowy w pamiÄ™ci i wychodzi przed otwarciem magazynu. Zapis miÄ™dzy sesjami wymaga osobnego, odizolowanego Ĺ›rodowiska.
- Aktywne garaĹĽe v147 to G01, G03, G04, G06, G07 i G08 pod `Workspace.CityBlockout.CityGarages`. G02 i G05 sÄ… w `ServerStorage.CityHeistGarageRecovery145`. Przed wdroĹĽeniem sprawdzaj wysokoĹ›Ä‡ gruntu promieniem znad terenu, obrys placu, poĹ‚oĹĽenie terminala oraz przejazd od preferowanego slotu do jezdni.
- Do porĂłwnaĹ„ wydajnoĹ›ci uĹĽywaj [staĹ‚ych punktĂłw benchmarku](docs/BENCHMARK_CITY_HEIST.md).
- Dokumentuj zmiany, wyniki testĂłw i decyzje w `docs/SESSION_RRRR-MM-DD.md`. [Audyt v143 i priorytety](docs/SESSION_2026-12-03.md)
- Przed każdą aktualizacją wykonaj kopię zapisanej wersji bazowej i zweryfikuj zgodność SHA-256. Kopię przechowuj poza repozytorium. Zachowaj `ServerStorage.LegacyVehicleArchive152` jako archiwum. KolejnoĹ›Ä‡ prac jest w [punkcie wznowienia](docs/SESSION_2026-12-07_PHASE_II.md#nastÄ™pny-etap).
- CityHeistAgent v2.0 pozostaje w miejscu do zakoĹ„czenia testĂłw zastÄ…pienia go przez MCP.
