# Postać gracza

W v149–v150 menu i kreator działają przed pojawieniem się gracza w mieście. `CharacterEntry` uruchamia spawn R15 dopiero po przyjęciu profilu przez serwer. `CharacterCatalog` definiuje dozwolone opcje, a kopia w ReplicatedStorage służy wyłącznie do podglądu. Klient przekazuje indeksy, a serwer buduje nowy `HumanoidDescription` z własnego katalogu.

Dostępny jest jeden profil na konto. Katalog zawiera pięć odcieni skóry, po trzy opcje budowy i wzrostu, cztery palety kolorystyczne stroju, dwie fryzury, dwie dodatkowe twarze oraz jedną bluzę. Podgląd korzysta z jednego R15 w `WorldModel`. Można go obracać, przybliżać, losować ustawienia i resetować wybór. Własne imię jest opcjonalne i przechodzi przez filtr Roblox przed wyświetleniem. Nieudana filtracja przerywa zatwierdzenie.

Zapisany profil zawiera wybory wyglądu i przefiltrowane imię. Serwer odtwarza go po śmierci. Menu odczytuje obecność profilu, aby wyświetlić „Kontynuuj”. Cztery startowe palety zmieniają kolory stroju.

v151 dodaje City Threads przy elewacji Downtown i garderobę przy rejonie startu. Sklep ma podgląd stroju i odzież za walutę gry. Garderoba zapisuje trzy własne zestawy. Katalog obejmuje czarną bluzę, jasną kurtkę dżinsową, szarą kurtkę z kapturem, czarne joggery i brązowe cargo. Wyposażenie, zakupy i zapisy wymagają użycia odpowiedniego terminala oraz braku Wanted i odsiadki. Zarost, dodatkowe akcesoria, osobne pakiety sylwetki i dwanaście złożonych presetów pozostają otwarte.

[Kreator](screenshots/v149/v149_creator.jpg) · [Sklep](screenshots/v151/v151_shop.jpg) · [Garderoba](screenshots/v151/v151_wardrobe.jpg) · [Dane profilu](DATASTORE_ARCHITECTURE.md)

W v153 City Threads dodaje cztery gotowe zestawy. Urban Streetwear, Black Streetwear i Sportswear można założyć z ubraniami startowymi. Luxury Casual wymaga kurtki dżinsowej w kolekcji. Potwierdzono wybór wszystkich czterech i blokadę przed zakupem kurtki. [Podgląd zestawu](screenshots/v153/v153_presets.jpg)
