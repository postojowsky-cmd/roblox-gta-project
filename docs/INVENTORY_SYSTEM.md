# Ekwipunek v153

Przycisk Ekwipunek lub klawisz I pokazuje nazwę, ilość i wartość dwóch fikcyjnych towarów. Limit gracza wynosi 8 sztuk. Neonowych modułów może być najwyżej 5, zapieczętowanych katalogów najwyżej 3. Interfejs odczytuje replikowany profil. Serwer przyjmuje wyłącznie identyfikator towaru, sam ustala pojedynczą sztukę, cenę i wynik. Zmiana pieniędzy oraz ekwipunku nie zawiera operacji oczekującej.

`InventoryState` normalizuje skład i reputację po odczycie. Zapis korzysta z istniejącego profilu gracza. Próba dwóch klientów potwierdziła niezależne zasoby i brak podwójnego rozliczenia u jednego kolekcjonera. Obsługa przedmiotów innych klas i pełna trwałość pozostają otwarte.

[Panel ekwipunku](screenshots/v153/v153_inventory.jpg) · [Architektura zapisu](DATASTORE_ARCHITECTURE.md)
