# L4Kalkulator

Program okienkowy dla systemu Windows (Lazarus / Free Pascal) do wyliczania wypłaty z uwzględnieniem pobytu na L4.

![image](https://github.com/user-attachments/assets/98105334-36e7-451a-ae00-c2917ec2dfa1)

## Założenia obliczeń

- **Potrącenie z pensji za L4**: 20% wynagrodzenia brutto proporcjonalnie do liczby dni L4 (`dni / 30`).
- **Potrącenie z dodatku motywacyjnego (25+) za L4**: 100% dodatku brutto proporcjonalnie do liczby dni L4 (`dni / 30`).
- **Podatki i składki**:
  - Skala podatkowa PIT: **12%** (I próg do 120 000 zł/rok) oraz **32%** (II próg), kwota zmniejszająca podatek **300 zł/mies.** (3600 zł/rok) stosowana przy pensji zasadniczej.
  - Składka zdrowotna: **9%** (nieodliczalna).
  - Model nie uwzględnia składek społecznych ZUS ani kosztów uzyskania przychodu (np. dla uposażeń niepodlegających składkom ZUS).

## Budowanie i testy

Projekt nie przechowuje w Git ścieżki do lokalnej instalacji Lazarusa. Przy pierwszym uruchomieniu skrypt [znajdz_lazarusa.ps1](znajdz_lazarusa.ps1) wykrywa lokalny `lazbuild.exe` i zapisuje jego ścieżkę w pliku `.lazbuild.local` (ignorowanym przez `.gitignore`). Kolejne uruchomienia odczytują ją bezpośrednio z `.lazbuild.local` bez ponownego wyszukiwania (odświeżenie wymusza flaga `-Refresh` / `-RefreshLazbuild`).

- Kompilacja wydań 32-bit i 64-bit:
  ```powershell
  .\buduj.ps1
  ```
  Opcjonalnie z ręcznym wskazaniem lub ponownym wyszukaniem `lazbuild.exe`:
  ```powershell
  .\buduj.ps1 -LazbuildPath "C:\sciezka\do\lazbuild.exe"
  .\buduj.ps1 -RefreshLazbuild
  ```
- Kompilacja i uruchomienie testów jednostkowych (`FPCUnit`):
  ```powershell
  $lazbuild = .\znajdz_lazarusa.ps1
  & $lazbuild -B tests\testrunner.lpi
  .\tests\testrunner.exe --all --format=plain
  ```
