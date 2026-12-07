# NPC w pilotażu Downtown

v153 dodaje dwa typy kontaktu R15. Dostawca pozostaje przy istniejącym placu załadunku. Kolekcjoner porusza się po dwóch punktach jednego odcinka chodnika i zatrzymuje na czas rozmowy. Tylko te dwa typy należą do nowego systemu. Policja i strażnicy pozostają w istniejących kontrolerach.

Obszar aktywacji to 160 studów od składu. Kontroler sprawdza graczy co 2 s, najwyżej dwa nowe Humanoidy jednocześnie. Po opuszczeniu obszaru niszczy kontakty i wygasza rozmowy. Pętlę można wyłączyć przez `MarketCatalog.enabled`. Wdrożenie nie rozciąga się na inne ulice.

[Benchmark pilotażu](BENCHMARK_CITY_HEIST.md#v153--pilotaż-npc)
