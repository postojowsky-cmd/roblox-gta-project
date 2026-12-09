# Inwentaryzacja pojazdów v155

Stan bazowy v154, odczyt przez Roblox Studio MCP w Edit. Znaleziono 52 instancje modeli w Workspace, ServerStorage i ReplicatedStorage, wliczając archiwum, kopie salonowe, szablony i obiekty testowe. Wyszukiwanie objęło fotele, atrybuty ofert, zespoły kół, nazwy pojazdów oraz modele z rozpoznawalną nazwą i nadwoziem lub podwoziem. Same siatki dekoracyjne bez tych cech mogą wymagać osobnego przeglądu.

- A obejmuje aktywnego Saaba. B oznacza kandydata z kodem i fotelem. Pakiety B wymagają weryfikacji przed użyciem. C oznacza kandydatów na wystawę z rozbudowanymi siatkami. D obejmuje bazowe podwozia, proste dekoracje i pozostałe obiekty testowe.
- Wymiary to obrys Studio, który może zawierać ukryte części. Sygnały wnętrza, świateł i zawieszenia pochodzą z nazw obiektów. Jakość wizualna, kompletność wnętrza i przejezdność wymagają prób w Studio.
- Dla Mercedesa wcześniejsza jazda jest potwierdzona przez właściciela. W Porsche, Lamborghini oraz pozostałych autach klasy B znaleziono kandydatów na mechanikę, bez potwierdzenia jazdy w tej sesji.
- Inicjalizator Porsche zawiera fabryczne punkty zawieszenia, sprężyny, zawiasy, silniki kół i ustawienia masy. Oddzielnej adaptacji wymaga przekazywanie fizyki klientowi, klonowanie interfejsu oraz automatyczne uruchamianie dodatków sieciowych. Mercedes i Lamborghini mają analogiczne zależności oraz procedury dźwięku i świateł odbierające zdarzenia klienta. Analiza statyczna ustaliła powierzchnię do przeglądu. Pakiety pozostają w archiwum lub w modelach źródłowych.

| Klasa | Ścieżka | Obrys w studach | MeshPart | VehicleSeat/Seat | Sprężyny/zawiasy | Skrypty/remotes | Sygnały z nazw |
|---|---|---|---:|---:|---:|---:|---|
| B | `ServerStorage.CityHeistDevelopmentRecovery.Car5` | 17.46 × 5.60 × 7.70 | 12 | 1/0 | 0/0 | 14/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.CityHeistVehicles.Saab_9_3_Turbo_X_Driveable` | 9.22 × 6.43 × 19.76 | 65 | 2/0 | 0/0 | 1/0 | chassis, light, suspension, wheel |
| A | `ServerStorage.CityHeistVehicles.Saab_9_3_Turbo_X_Ready` | 9.22 × 6.68 × 19.76 | 65 | 2/0 | 0/0 | 1/0 | chassis, light, suspension, wheel |
| D | `ServerStorage.CityHeistVehicles.StarterSedan` | 7.40 × 4.60 × 11.00 | 0 | 1/0 | 0/0 | 0/0 | chassis |
| B | `ServerStorage.CityHeistVehicles.StarterSedan` | 7.40 × 4.95 × 11.00 | 0 | 1/0 | 0/0 | 1/0 | chassis |
| B | `ServerStorage.CityHeistVehicles.StarterSedan_V2` | 7.40 × 4.57 × 12.35 | 0 | 1/0 | 0/0 | 1/0 | chassis, light, wheel |
| B | `ServerStorage.CityHeistVehicles.StarterSedan_V2_Backup` | 7.38 × 4.77 × 12.35 | 0 | 1/0 | 0/0 | 1/0 | chassis, light, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.2023 Porsche 911 GT3 RS (992)` | 9.13 × 5.53 × 18.25 | 147 | 2/0 | 4/32 | 41/6 | chassis, interior, light, suspension, tune, wheel |
| D | `ServerStorage.LegacyVehicleArchive152.A-Chassis 1.7.2` | 7.00 × 3.55 × 15.39 | 0 | 1/0 | 6/16 | 19/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car1` | 17.27 × 5.51 × 8.39 | 8 | 1/0 | 0/0 | 17/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car2` | 7.59 × 5.30 × 18.13 | 17 | 1/0 | 0/0 | 18/2 | chassis, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car3` | 16.63 × 5.92 × 7.90 | 8 | 1/0 | 0/0 | 14/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car4` | 9.14 × 4.58 × 16.72 | 14 | 1/0 | 0/0 | 14/2 | chassis, interior, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car6` | 7.30 × 5.10 × 15.66 | 16 | 1/0 | 0/0 | 14/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car7` | 15.49 × 6.05 × 7.36 | 12 | 1/0 | 0/0 | 14/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Car8` | 8.60 × 5.48 × 18.05 | 14 | 1/0 | 0/0 | 14/2 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Mercedes-Benz AMG GT 63 S` | 11.48 × 6.77 × 24.57 | 196 | 4/0 | 0/0 | 29/4 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LegacyVehicleArchive152.Saab` | 8.44 × 6.17 × 19.11 | 14 | 4/0 | 0/0 | 20/1 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LuxuryShowroomCars.Lamborghini Aventador SVJ` | 9.16 × 5.28 × 19.17 | 183 | 2/0 | 0/0 | 62/13 | chassis, interior, light, tune, wheel |
| B | `ServerStorage.LuxuryShowroomCars.Mercedes-Benz AMG GT 63 S` | 11.48 × 6.77 × 24.57 | 196 | 4/0 | 0/0 | 29/4 | chassis, light, suspension, tune, wheel |
| B | `ServerStorage.LuxuryShowroomCars.Saab 9-3 Turbo X` | 9.22 × 6.43 × 19.76 | 49 | 1/0 | 0/0 | 15/1 | chassis, light, suspension, tune, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Lamborghini Aventador SVJ_DISPLAY` | 8.12 × 4.68 × 17.00 | 183 | 2/0 | 0/0 | 0/1 | interior, light, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Mercedes-Benz AMG GT 63 S_DISPLAY` | 7.94 × 4.69 × 17.01 | 196 | 4/0 | 0/0 | 0/2 | light, suspension, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Saab 9-3 Turbo X_DISPLAY` | 7.93 × 5.53 × 17.00 | 49 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Lamborghini Aventador SVJ_DISPLAY` | 8.12 × 4.68 × 17.00 | 183 | 2/0 | 0/0 | 0/1 | interior, light, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Mercedes-Benz AMG GT 63 S_DISPLAY` | 7.94 × 4.69 × 17.01 | 196 | 4/0 | 0/0 | 0/2 | light, suspension, wheel |
| C | `ServerStorage.MapBackup135.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Saab 9-3 Turbo X_DISPLAY` | 7.93 × 5.53 × 17.00 | 49 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `ServerStorage.OwnerMansionTemplate.2018 Porsche GT3RS` | 9.60 × 5.59 × 19.14 | 93 | 2/0 | 4/10 | 0/11 | light, suspension, wheel |
| C | `ServerStorage.OwnerMansionTemplate.Porsche 918 Spyder` | 10.05 × 5.49 × 21.29 | 115 | 2/0 | 4/0 | 0/3 | light, suspension, wheel |
| C | `ServerStorage.OwnerMansionTemplate.System.Car` | 10.21 × 5.34 × 20.10 | 107 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.2023 Porsche 911 GT3 RS (992)` | 9.13 × 5.53 × 18.25 | 147 | 2/0 | 4/32 | 0/0 | chassis, interior, light, suspension, wheel |
| D | `Workspace.A-Chassis 1.7.2` | 7.00 × 3.55 × 15.39 | 0 | 1/0 | 6/16 | 0/0 | suspension, wheel |
| D | `Workspace.Car1` | 17.27 × 5.51 × 8.39 | 8 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| D | `Workspace.Car2` | 7.59 × 5.30 × 18.13 | 17 | 1/0 | 0/0 | 0/0 | suspension, wheel |
| D | `Workspace.Car3` | 16.63 × 5.92 × 7.90 | 8 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| D | `Workspace.Car4` | 9.14 × 4.58 × 16.72 | 14 | 1/0 | 0/0 | 0/0 | interior, light, suspension, wheel |
| D | `Workspace.Car6` | 7.30 × 5.10 × 15.66 | 16 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| D | `Workspace.Car7` | 15.49 × 6.05 × 7.36 | 12 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| D | `Workspace.Car8` | 8.60 × 5.48 × 18.05 | 14 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Lamborghini Aventador SVJ_DISPLAY` | 8.12 × 4.68 × 17.00 | 183 | 2/0 | 0/0 | 0/1 | interior, light, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Mercedes-Benz AMG GT 63 S_DISPLAY` | 7.94 × 4.69 × 17.01 | 196 | 4/0 | 0/0 | 0/2 | light, suspension, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_1.LuxuryCarExhibition.Saab 9-3 Turbo X_DISPLAY` | 7.93 × 5.53 × 17.00 | 49 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Lamborghini Aventador SVJ_DISPLAY` | 8.12 × 4.68 × 17.00 | 183 | 2/0 | 0/0 | 0/1 | interior, light, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Mercedes-Benz AMG GT 63 S_DISPLAY` | 7.94 × 4.69 × 17.01 | 196 | 4/0 | 0/0 | 0/2 | light, suspension, wheel |
| C | `Workspace.CityBlockout.GameplayLocations.Dealership_2.LuxuryCarExhibition.Saab 9-3 Turbo X_DISPLAY` | 7.93 × 5.53 × 17.00 | 49 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.CityOwnerEstate105.OwnerMansion.OwnerMansionTemplate.2018 Porsche GT3RS` | 8.31 × 4.84 × 16.57 | 93 | 2/0 | 4/10 | 0/0 | light, suspension, wheel |
| C | `Workspace.CityOwnerEstate105.OwnerMansion.OwnerMansionTemplate.Porsche 918 Spyder` | 8.70 × 4.75 × 18.43 | 115 | 2/0 | 4/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.CityOwnerEstate105.OwnerMansion.OwnerMansionTemplate.System.Car` | 8.84 × 4.62 × 17.40 | 107 | 1/0 | 0/0 | 0/0 | light, suspension, wheel |
| C | `Workspace.Mercedes-Benz AMG GT 63 S` | 11.48 × 6.77 × 24.57 | 196 | 4/0 | 0/0 | 0/0 | light, suspension, wheel |
| D | `Workspace.Saab` | 8.44 × 6.17 × 19.11 | 14 | 4/0 | 0/0 | 0/0 | light, suspension, wheel |
| B | `Workspace.StarterSedan_Test` | 7.40 × 4.95 × 11.00 | 0 | 1/0 | 0/0 | 1/0 | chassis |
| B | `Workspace.StarterSedan_V2_Test` | 7.38 × 4.77 × 12.35 | 0 | 1/0 | 0/0 | 1/0 | chassis, light, wheel |

## Kolejność adaptacji

1. Porsche 911 GT3 RS z zachowaniem istniejących sprężyn, geometrii kół i ustawień masy. Odseparować mechanikę od dodatków i zastąpić klientowskie sterowanie fizyką wejściem obsługiwanym przez serwer.
2. Mercedes-AMG GT 63 S po próbie przejazdu pełnowymiarowego egzemplarza. Model testowy z salonu ma inną skalę niż szablon.
3. Lamborghini Aventador SVJ, następnie pozostałe klasy B z archiwum, po ustaleniu modelu i licencji oraz weryfikacji ich zależności.
