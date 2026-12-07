# Architektura danych

`CityHeistDataStore` w `ServerScriptService.CityHeistRojo` jest jedynym skryptem zapisu postępów. Zachowuje magazyn `CityHeist_PlayerData_V1` i klucze `Player_<UserId>`. Schemat V2 dodaje zatwierdzony wygląd i informację o odebraniu premii za pierwszą pracę kurierską. v151 dopisuje opcjonalną kolekcję odzieży i trzy zapisane zestawy. Odczyt starszego formatu zachowuje saldo i listę samochodów. Starszemu wyglądowi uzupełnia brakujące pole spodni.

W v150 serwer pobiera profil przez `UpdateAsync`, ustanawiając blokadę z tokenem sesji i terminem ważności. Autosave co 60 sekund odświeża blokadę; zapis przy wyjściu lub zamknięciu serwera próbuje ją zwolnić. Zapis wymaga zgodności tokenu i udanego wczytania. Operacje z błędami API ponawiane są maksymalnie trzy razy. Brak gotowego profilu blokuje wejście do miasta.

v152 wydziela atomowe operacje blokady do `ProfileLease`. Test przez adapter pamięciowy potwierdził błędy odczytu i zapisu bez utraty rekordu, odczyt danych V1, zapis V2 i ponowny odczyt, konflikt blokady oraz odrzucenie zapisu ze starej sesji po wygaśnięciu. v153 zapisuje w tym samym rekordzie `MarketProfile`, zawierający ekwipunek rynku, reputację i liczbę sprzedaży. Adapter sprawdził ścieżki logiki blokady, przy zachowanej izolacji wszystkich lokalnych sesji Studio.

### Próba zamknięta po zatwierdzeniu przez właściciela

1. Utwórz **osobne prywatne doświadczenie** z innym GameId i opublikuj do niego kopię v153. Drugie miejsce pod tym samym GameId dzieli magazyn. [Data stores — Roblox Creator Hub](https://create.roblox.com/docs/cloud-services/data-stores)
2. Udostępnij je wybranym testerom. Uruchom przez klienta Roblox. Strażnik Studio w kodzie pozostaje aktywny.
3. Na koncie testowym zapisz saldo po dostawach, auto, ubranie, outfit oraz przynajmniej jedną pozycję ładunku i reputację. Zamknij klienta, wejdź ponownie i porównaj każdą wartość. Sprawdź również zamknięcie serwera po zapisie.
4. W oddzielnym teście wywołaj konflikt dwóch serwerów dla dedykowanego rekordu testowego i sprawdź, czy tylko właściciel aktualnego tokenu może zapisać. Porównaj stan początkowy i końcowy po symulowanej awarii. Zweryfikuj budżety, opóźnienie autosave i zachowanie czystego nowego konta.

Próby zapisów chmurowych i migracja faktycznych danych pozostają BLOCKED do czasu utworzenia tego doświadczenia.
