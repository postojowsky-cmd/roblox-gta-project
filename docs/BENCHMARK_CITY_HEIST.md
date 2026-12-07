# Benchmark City Heist

Uruchamiaj przez MCP na lokalnej kopii z wyłączonym DataStore w Studio. Zapisz wersję mapy, sprzęt, rozmiar i ustawienia grafiki klienta oraz tryb okna. Porównuj te same ustawienia i tę samą kolejność punktów. Próbki z okna działającego w tle oznacz jako ograniczone środowiskiem.

| Punkt | Kamera XYZ | Cel kamery XYZ |
|---|---|---|
| Downtown, ulica | 0, 5, 50 | 55, 10, 99 |
| Downtown, panorama | 100, 215, 100 | 0, 20, 0 |
| Spawn | 100, 7, 100 | 45, 10, 63 |
| Punkt porównawczy G07 | −78, 6, 706 | −60, 4, 730 |
| Aktywny garaż G04 | 680, 5, −109 | 718, 4, −78 |
| Rezydencja | 1129, 125.3, 735 | 1047, 121, 634 |
| Przedmieścia | −600, 5, 360 | −560, 8, 423 |
| Skraj lasu i góry | −600, 5, 565 | −595, 11, 680 |

1. W testowym serwerze przesuń postać do punktu kamery i zakotwicz na czas próbki, aby streaming działał względem tego punktu.
2. Na kliencie ustaw kamerę `Scriptable` z `CFrame.lookAt`. W pomiarze sesji 02 odczekano 2 sekundy. Przy kolejnych pomiarach zanotuj także próbkę po ustabilizowaniu liczby doczytanych części.
3. Zbierz 90 odstępów `RenderStepped`. Podaj średnią i 86. element posortowanej próbki jako p95. Dla każdej lokacji warto zebrać trzy przebiegi przed i po jednej konkretnej zmianie.
4. Odczytaj `Stats:GetTotalMemoryUsageMb()` i `Stats.PhysicsStepTime` na kliencie, a czas fizyki także na serwerze. Współdzielonego procesu Studio nie sumuj. Uzupełnij `SceneAnalysisService:GetTriangleCompositionAsync()` oraz liczniki BaseParts i MeshParts. Części w drzewie klienta pokazują stan streamingu, a wywołania rysowania i trójkąty obciążenie bieżącego widoku.
5. Zatrzymaj Play, żeby usunąć tymczasowe ustawienia kamery i postaci. Porównaj p95 z 33,33 ms dla 30 FPS i 16,67 ms dla 60 FPS. Wspólny limit klatek niezależny od obciążenia wymaga powtórzenia na aktywnym kliencie.

W sesji 03 użyto 60 klatek i 57. elementu jako p95. Kontrolę obciążenia wykonano w punkcie Downtown z kamerą skierowaną w niebo (cel 0, 200, 51), utrzymując pozycję gracza. Przy próbie z fokusem pozostaw tę samą kamerę i jakość grafiki. Rejestruj stan okna oraz osobno czasy RenderStepped, CPU renderingu, GPU i fizyki. Odczyt GPU bliski zeru w ukrytym Studio traktuj jako niepotwierdzony.

## v151 — próbki diagnostyczne

Lokalne Play, 1334 × 560, Studio uruchomione jako osobny proces, fokus niezweryfikowany. Jeden klient, po 90 klatek, 2 s na streaming przy każdej pozycji. Pamięć dotyczy wspólnego procesu. Wynik jest próbką z tej sesji, bez wnioskowania o wydajności produkcyjnej lub wpływie poszczególnych zmian.

| Punkt | Średnia ms | p95 ms | CPU render ms | GPU render ms | Fizyka klient ms | Fizyka serwer ms | Pamięć MB | Części | MeshParts |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Downtown | 16,67 | 17,85 | 7,60 | 1,69 | 0,01 | 0,00 | 5671 | 28133 | 8736 |
| Przedmieścia | 16,67 | 18,60 | 6,54 | 4,98 | 0,00 | 0,15 | 5685 | 19762 | 8526 |
| Las | 16,66 | 17,88 | 5,86 | 1,81 | 0,00 | 0,06 | 5683 | 18118 | 8853 |
| Rezydencja | 16,52 | 18,78 | 13,09 | 8,63 | 0,09 | 0,03 | 5790 | 23934 | 5180 |
| G04 | 16,67 | 18,28 | 9,91 | 17,11 | 0,06 | 0,36 | 5808 | 36097 | 5866 |

Odrębna próbka v150 podczas napadu w Banku 3 miała średnią 66,65 ms, p95 67,96 ms i 5591 MB. Jej limit różnił się od pomiarów v151. Przejazd w v150 sprawdził grywalność trasy, bez pomiarów renderingu. Brakuje porównywalnych prób dynamicznych jazdy i pościgu, profilu na słabszym urządzeniu oraz dłuższego pomiaru streamingu.

## v153 — pilotaż NPC

Ta sama kamera przy składzie, 1334 × 560, jeden klient, 90 klatek na próbkę, fokus niepotwierdzony. Po zmianie włącznika odczekano 3,2 s.

| Stan | Nowi NPC | Średnia ms | p95 ms | CPU render ms | GPU render ms | Pamięć MB |
|---|---:|---:|---:|---:|---:|---:|
| Rynek wyłączony | 0 | 16,67 | 17,88 | 7,48 | 1,27 | 5528 |
| Rynek włączony | 2 | 16,67 | 17,90 | 6,14 | 2,30 | 5517 |

Próbki z jednego przebiegu nie określają wpływu rozszerzenia obszaru NPC na cały serwer. Ruchu ulicznego nie uruchamiano.
