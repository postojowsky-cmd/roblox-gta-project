# Samochody i garaże

Jeden model przechodzi pełną ścieżkę salon → zakup → garaż → jazda. Saab 9-3 Turbo X kosztuje 45 000 $. Modele wystawowe oznaczono jako „Wkrótce”. Serwer odrzuca sprzedaż pozostałych aut. Zlecenie kuriera zapewnia brakujące 40 000 $ podczas pierwszego ukończenia.

Sześć garaży G01, G03, G04, G06, G07 i G08 ma łącznie 36 stanowisk. Panel otwiera E. Kierowca wsiada klawiszem F i wysiada spacją. Serwer sprawdza własność, odległość, zajętość stanowisk i duplikaty. v150 usuwa aktywne auto także przy usuwaniu postaci. W SavedPlace pojazdy są klonowane z istniejącego szablonu, a siła napędu pozostaje pozioma po poprawce v148.

Wykonano jazdę Saabem z G07 do Banku 3 w v150. W v148 pełną pętlę zwrotu i ponownego wyjęcia przeprowadzono w G06 i G07. Kolejne modele wymagają sprawdzenia praw do wykorzystania, fizyki z kierowcą, wyjazdu z garażu i replikacji w dwóch rzeczywistych klientach.

Od v152 konfiguracja ceny, szablonu i prześwitu dostępnego auta jest współdzielona przez salon i spawn. Starsze oryginały w `ServerStorage.LegacyVehicleArchive152` stanowią materiał roboczy. Ich odpowiedniki w mieście zachowują modele i materiały, są statyczne i pozbawione interakcji. Próba dwóch klientów w G07 potwierdziła dwa odrębne stanowiska i sprzątanie auta po wyjściu właściciela. [Audyt](SESSION_2026-12-07_PHASE_II.md#audyt-starszych-pojazdów)
