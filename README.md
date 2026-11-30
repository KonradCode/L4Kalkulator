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

- Kompilacja wydań 32-bit i 64-bit:
  ```powershell
  .\buduj.ps1
  ```
- Kompilacja i uruchomienie testów jednostkowych (`FPCUnit`):
  ```powershell
  C:\lazarus4\lazbuild.exe -B tests\testrunner.lpi
  .\tests\testrunner.exe --all --format=plain
  ```
