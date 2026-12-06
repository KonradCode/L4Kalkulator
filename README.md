# L4Kalkulator

Program okienkowy dla systemu Windows (**Lazarus / Free Pascal**) do wyliczania wypłaty z uwzględnieniem pobytu na L4.

![L4 Kalkulator](docs/screenshot.png)

## Funkcje programu

- **Zakładka „Jeden miesiąc”**: wyliczenie potrąceń z pensji brutto i dodatku motywacyjnego (25+) oraz kwot netto (I próg, II próg, Razem netto) dla pojedynczego miesiąca (`0–31` dni L4).
- **Zakładka „Zakres miesięcy”**:
  - **Zakres obliczeń** (`Od miesiąca` – `Do miesiąca`): wybór miesięcy, których wypłaty są analizowane.
  - **Ilość dni L4**: łączna liczba dni zwolnienia rozliczana kolejno na wybrane miesiące (z rozbiciem miesiąc po miesiącu w tabeli oraz sumą potrąceń i wypłat netto).
- **Kalendarz L4 (`Z kalendarza...`)**: osobne okno dialogowe z dwoma kalendarzami (`Data początku L4` – `Data końca L4`), które wylicza dokładną liczbę dni kalendarzowych L4 i może automatycznie ustawić wybrany zakres miesięcy.

## Założenia obliczeń

- **Potrącenie z pensji za L4**: 20% wynagrodzenia brutto proporcjonalnie do liczby dni L4 (`dni / 30`, w pojedynczym miesiącu ograniczone do 20% pensji).
- **Potrącenie z dodatku motywacyjnego (25+) za L4**: 100% dodatku brutto proporcjonalnie do liczby dni L4 (`dni / 30`, w pojedynczym miesiącu ograniczone do 100% dodatku).
- **Podatki i składki**:
  - Skala podatkowa PIT: **12%** (I próg do 120 000 zł/rok) oraz **32%** (II próg), kwota zmniejszająca podatek **300 zł/mies.** (3600 zł/rok) stosowana przy pensji zasadniczej.
  - Składka zdrowotna: **9%** (nieodliczalna).
  - Model nie uwzględnia składek społecznych ZUS ani kosztów uzyskania przychodu (np. dla uposażeń niepodlegających składkom ZUS).

## Struktura projektu

- `oknoglowne.pas`, `oknoglowne.lfm` — główne okno aplikacji z zakładkami `Jeden miesiąc` i `Zakres miesięcy`
- `oknozakresdni.pas`, `oknozakresdni.lfm` — okno dialogowe kalendarza do wyliczania liczby dni L4
- `l4.pas` — logika potrąceń L4 oraz rozliczeń miesięcznych i wielomiesięcznych
- `podatek.pas` — wyliczanie zaliczki PIT, składki zdrowotnej oraz parsowanie kwot PL
- `wersja.pas` — odczyt numeru wersji z zasobów EXE
- `tests/` — testy jednostkowe `FPCUnit` (`testrunner.lpi`)
- `znajdz_lazarusa.ps1` — lokalne wykrywanie i cache'owanie ścieżki `lazbuild.exe` (`.lazbuild.local`)
- `buduj.ps1` — kompilacja wydań 32-bit (`L4Kalkulator.exe`) i 64-bit (`L4Kalkulator64.exe`)
- `skrypty/publikuj_release.ps1` — automatyczne budowanie i publikacja wydania na GitHubie przez `gh` CLI

## Budowanie i testy (Lazarus / FPC)

Projekt nie przechowuje w Git ścieżki do lokalnej instalacji Lazarusa. Przy pierwszym uruchomieniu skrypt [znajdz_lazarusa.ps1](znajdz_lazarusa.ps1) wykrywa lokalny `lazbuild.exe` i zapisuje jego ścieżkę w pliku `.lazbuild.local` (ignorowanym przez `.gitignore`). Kolejne uruchomienia odczytują ją bezpośrednio z `.lazbuild.local` bez ponownego wyszukiwania (odświeżenie wymusza flaga `-Refresh` / `-RefreshLazbuild`).

```powershell
# Budowanie wersji 32-bit i 64-bit z automatycznym podbiciem BuildNr
powershell -ExecutionPolicy Bypass -File .\buduj.ps1

# Budowanie bez zmiany numeru BuildNr
powershell -ExecutionPolicy Bypass -File .\buduj.ps1 -NoBump

# Ręczne wskazanie lub ponowne wyszukanie lazbuild.exe
powershell -ExecutionPolicy Bypass -File .\buduj.ps1 -LazbuildPath "C:\sciezka\do\lazbuild.exe"
powershell -ExecutionPolicy Bypass -File .\buduj.ps1 -RefreshLazbuild
```

### Testy jednostkowe (`FPCUnit`)

```powershell
$lazbuild = .\znajdz_lazarusa.ps1
& $lazbuild -B tests\testrunner.lpi
.\tests\testrunner.exe --all --format=plain
```

## Publikowanie na GitHubie (`gh` CLI)

Wymagane jest zainstalowane i zalogowane narzędzie [GitHub CLI (`gh`)](https://cli.github.com/):

```powershell
# Sprawdzenie logowania (w razie potrzeby: gh auth login)
gh auth status
```

### Wypchnięcie zmian kodu na GitHub (`main`)

```powershell
git add -A
git commit -m "Opis zmian"
git push origin main
```

### Publikacja nowego wydania (GitHub Release) z binarkami

Możesz użyć gotowego skryptu, który podbije `BuildNr`, skompiluje `L4Kalkulator.exe` oraz `L4Kalkulator64.exe` i utworzy Release na GitHubie:

```powershell
# Podbija BuildNr, buduje W32 + W64 i publikuje release
powershell -ExecutionPolicy Bypass -File .\skrypty\publikuj_release.ps1

# Publikacja bez podbijania BuildNr (z własnym opisem lub jako szkic)
powershell -ExecutionPolicy Bypass -File .\skrypty\publikuj_release.ps1 -NoBump -Notes "Opis wydania"
powershell -ExecutionPolicy Bypass -File .\skrypty\publikuj_release.ps1 -NoBump -Draft
```

Albo bezpośrednio poleceniami `gh`:

```powershell
# Utworzenie nowego wydania i załączenie obu plików EXE
gh release create 1.1.1.13 L4Kalkulator.exe L4Kalkulator64.exe --title "Wersja 1.1.1.13" --generate-notes

# Dogranie lub podmiana pliku w istniejącym wydaniu
gh release upload 1.1.1.13 L4Kalkulator.exe L4Kalkulator64.exe --clobber
```
