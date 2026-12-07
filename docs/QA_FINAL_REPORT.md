# QA v149–v151

PASS oznacza wynik zaobserwowany w Studio. Przebieg pojedynczego gracza v150 rozpoczęto od menu, a potem wykonano trasę pieszo i autem, bez teleportacji lub dopłaty testowej. Rozszerzenie wyglądu przetestowano osobno na v149. Wyniki garaży z v148 pozostają materiałem porównawczym. Zapis trwały, sprzęt i końcowa wydajność wymagają osobnego środowiska lub urządzeń.

| Próba | Status |
|---|---|
| **Pierwsze wejście** | |
| 1. Uruchomienie | PASS |
| 2. Menu główne | PASS |
| 3. Kreator | PASS |
| 4. Sylwetka | NOT TESTED |
| 5. Twarz | PASS |
| 6. Fryzura | PASS |
| 7. Odcień skóry | NOT TESTED |
| 8. Bluza | PASS |
| 9. Akcesoria | NOT TESTED |
| 10. Obrót | PASS |
| 11. Gotowa paleta | PASS |
| 12. Zatwierdzenie | PASS |
| 13. Spawn | PASS |
| 14. Instrukcja | PASS |
| 15. HUD | PASS |
| **Ekonomia** | |
| 16. Pierwszy zarobek | PASS |
| 17. Nagroda za zlecenie | PASS |
| 18. Zakup samochodu | PASS |
| 19. Zakup ubrania | PASS |
| 20. Zakup bez środków | NOT TESTED |
| 21. Wielokrotne odebranie nagrody | NOT TESTED |
| **Samochody** | |
| 22. Salon | PASS |
| 23. Wybór pojazdu | PASS |
| 24. Zakup | PASS |
| 25. Otwarcie garażu E | PASS |
| 26. Wyjęcie | PASS |
| 27. Wejście F | PASS |
| 28. Jazda | PASS |
| 29. Skręcanie | PASS |
| 30. Hamowanie | PASS |
| 31. Cofanie | NOT TESTED |
| 32. Wysiadanie | PASS |
| 33. Parkowanie | NOT TESTED |
| 34. Schowanie | NOT TESTED |
| 35. Ponowne wyjęcie | NOT TESTED |
| 36. Duplikacja | NOT TESTED |
| 37. Pełny parking | NOT TESTED |
| **Napady i policja** | |
| 38. Dotarcie do banku | PASS |
| 39. Wejście do banku | PASS |
| 40. Napad | PASS |
| 41. Odliczanie | PASS |
| 42. Wypłata | PASS |
| 43. Wanted | PASS |
| 44. Policja | PASS |
| 45. Pościg pieszy i zatrzymanie | NOT TESTED |
| 46. Pościg samochodowy | NOT TESTED |
| 47. Ucieczka | NOT TESTED |
| 48. Zakończenie Wanted przy areszcie | PASS |
| 49. Zatrzymanie | PASS |
| 50. Więzienie | PASS |
| 51. Zakończenie kary | PASS |
| 52. Powrót do gry | PASS |
| **Personalizacja** | |
| 53. Sklep odzieżowy | PASS |
| 54. Przymierzanie w sklepie | PASS |
| 55. Zakup ubrania | PASS |
| 56. Zmiana outfitu po spawnie | PASS |
| 57. Zapis outfitu w garderobie | PASS |
| 58. Ponowne założenie outfitu | PASS |
| 59. Odrzucenie niedozwolonego AssetId | NOT TESTED |
| **Dane i respawn** | |
| 60. Śmierć | PASS |
| 61. Reset Character | NOT TESTED |
| 62. Przywrócenie wyglądu | PASS |
| 63. Przywrócenie HUD po śmierci | NOT TESTED |
| 64. Garaż po respawnie | NOT TESTED |
| 65. Ponowne wejście | NOT TESTED |
| 66. Przywrócenie trwałych danych | BLOCKED |
| 67. Nieudane wczytanie | BLOCKED |
| 68. Ochrona przed utratą trwałych danych | BLOCKED |
| **Multiplayer** | |
| 69. Dwóch klientów | PASS |
| 70. Niezależne saldo | PASS |
| 71. Niezależne auta | NOT TESTED |
| 72. Niezależne postacie | PASS |
| 73. Niezależne outfity | NOT TESTED |
| 74. Równoczesny garaż | NOT TESTED |
| 75. Równoczesny napad | NOT TESTED |
| 76. Indywidualne Wanted | NOT TESTED |
| 77. Odrzucenie schowania cudzego auta | NOT TESTED |
| 78. Nieautoryzowany zakup | NOT TESTED |
| 79. Wyjście gracza | NOT TESTED |
| **Interfejs** | |
| 80. Skalowanie GUI | NOT TESTED |
| 81. Menu główne | PASS |
| 82. Ustawienia animacji menu | PASS |
| 83. Mapa i kompas | PASS |
| 84. Wybór waypointu | NOT TESTED |
| 85. Powiadomienia | PASS |
| 86. Mysz i klawiatura | PASS |
| 87. Dotyk | BLOCKED |
| 88. Fizyczny kontroler | BLOCKED |

W pojedynczej sesji odnotowano zarobek 40 000 $, zakup Saaba za 45 000 $, wypłatę 4 863 $ w Banku 3, Wanted 3, trzy jednostki policji i rozpoczęcie odsiadki przy 114 s. Po karze `InPrison=false`, `WantedLevel=0`, saldo 4 863 $ oraz aktywna kamera i HUD w mieście. Początkowa próba nowego HUD-u ujawniła błąd typu pozycji panelu. Po poprawce potwierdzono saldo, zdrowie, cel, drogę samochodem i mapę. Mercedes w salonie wyświetlił „Wkrótce” bez przycisku zakupu.

[Menu](screenshots/v149/v149_menu.jpg) · [Kreator](screenshots/v149/v149_creator.jpg) · [Instrukcja](screenshots/v149/v149_onboarding.jpg) · [Mapa](screenshots/v150/v150_map.jpg) · [Zakup](screenshots/v150/v150_purchase.jpg) · [Jazda](screenshots/v150/v150_drive.jpg) · [Napad](screenshots/v150/v150_bank.jpg) · [Więzienie](screenshots/v150/v150_prison.jpg)

Diagnostyka dwóch klientów v150 użyła klientowskiego wywołania zgłoszenia profilu i zmiany 100 $ wyłącznie w pamięci, z osobnym saldem drugiego klienta. Potwierdza izolację stanu i dwa spawny. Nie zastępuje testu wspólnej rozgrywki dwóch graczy.

Na v151 każdy z sześciu garaży otwarto klawiszem E po podejściu od strony placu. W odrębnej próbie sklep pobrał 475 $ za kurtkę, kolejna akcja założenia nie obciążyła salda, a garderoba odtworzyła zapisany zestaw i odrzuciła próbę przy Wanted. Po śmierci kurtka została przywrócona. „Kontynuuj” przetestowano z profilem przygotowanym w pamięci Studio. Praca Cleaning wysłała sygnał nagrody po czynnościach wykonanych z GUI w osobnej próbie diagnostycznej.

W odrębnych próbach v151 ustawiono postać przed Bankiem 1 i Bankiem 2. W obu gracz przeszedł przez wejście i drzwi skarbca oraz rozpoczął napad klawiszem E. Opuszczenie sejfu w Banku 1 przerwało napad bez wypłaty. Bank 2 wypłacił 4 733 $ i wyłączył prompt sejfu na czas odnowienia. Bank 3 przeszedł wcześniej pełną próbę v150.

[City Threads](screenshots/v151/v151_shop.jpg) · [Garderoba](screenshots/v151/v151_wardrobe.jpg)

## Regresja v152–v153

Poprzednie 88 prób pozostaje zapisem sesji pierwotnych. Wyniki ukierunkowanej regresji i prób współbieżności znajdują się w [sesji v152–v153](SESSION_2026-12-07_PHASE_II.md#wyniki). Osobne testy dwóch klientów objęły sloty garażu i wyjście gracza, równoczesne napady oraz współdzielonego kolekcjonera. Na adapterze przeszły awarie odczytu i zapisu oraz konflikt sesji. Trwały profil w Roblox, sprzęt, pełny pościg wieloosobowy, ujemne transakcje poza udostępnionym interfejsem i ruch uliczny wymagają dalszej weryfikacji.

[Skład](screenshots/v153/v153_supplier.jpg) · [Ekwipunek](screenshots/v153/v153_inventory.jpg) · [Kolekcjoner](screenshots/v153/v153_buyer.jpg) · [Zestawy](screenshots/v153/v153_presets.jpg)
