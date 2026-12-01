---
trigger: model_decision
description: Zasady pisania, budowania i testowania projektów w Lazarus / Free Pascal (tryb objfpc, lazbuild, FPCUnit). Używaj przy każdej pracy nad kodem Pascal/Lazarus, LCL, formularzami .lfm, testami FPCUnit lub przy tworzeniu nowych projektów w tym środowisku.
---

# Zasady pracy w Lazarus / Free Pascal (`objfpc`)

## Środowisko i budowanie
- **Nie zapisuj w repozytorium na sztywno ścieżek do lokalnej instalacji Lazarusa** (np. `C:\lazarus4`, `C:\lazarus3_8`).
- Lokalizacja `lazbuild.exe` jest wyszukiwana jednorazowo i zapisywana lokalnie w ignorowanym przez Git pliku `.lazbuild.local` przez skrypt `.\znajdz_lazarusa.ps1`:
  - jeśli `.lazbuild.local` już istnieje i wskazuje na istniejący `lazbuild.exe`, używaj go bezpośrednio bez ponownego skanowania systemu,
  - w przeciwnym razie uruchom `powershell -ExecutionPolicy Bypass -File .\znajdz_lazarusa.ps1` (który sprawdza kolejno: `$env:LAZBUILD` / `$env:LAZARUS_DIR`, `PATH`, uruchomiony proces `lazarus.exe`, `%LOCALAPPDATA%\lazarus\environmentoptions.xml`, rejestr Windows oraz `C:\lazarus*` / `Program Files\Lazarus*` i zapisuje wynik w `.lazbuild.local`; do wymuszenia ponownego wyszukania służy `-Refresh`).
- Do kompilacji wydań używaj `.\buduj.ps1` (korzysta z `.lazbuild.local` / `znajdz_lazarusa.ps1`), a do bezpośredniej weryfikacji projektów (`.lpi`) i pakietów (`.lpk`) używaj wykrytego lokalnie narzędzia:
  `<ścieżka_do_lazbuild.exe> <plik.lpi>`
- Jeśli używasz niestandardowego katalogu konfiguracji IDE (zamiast domyślnego profilu użytkownika), przekazuj `--pcp="<ścieżka>"`.
- Po każdej istotnej zmianie w kodzie sprawdź kompilację przez `lazbuild.exe` — nie kończ zadania z błędami kompilacji.
- Jeśli na Windowsie `lazbuild.exe` nie może nadpisać pliku `.exe`, poinformuj użytkownika, że uruchomiona aplikacja (np. z IDE Lazarusa) blokuje plik wykonywalny.

## Dialekt Free Pascal (`objfpc`)
- Każdy nowy unit i program zaczynaj od `{$mode objfpc}{$H+}` (chyba że istniejący plik ma inny tryb, którego nie należy zmieniać bez powodu).
- Przestrzegaj składni `objfpc`:
  - przy referencjach do procedur/metod używaj operatora `@` (np. `Button1.OnClick := @Button1Click;`),
  - do typów generycznych używaj `specialize` / `generic` zgodnie z trybem `objfpc` (lub modułów `fgl` / `Generics.Collections` w sposób poprawny dla `objfpc`),
  - pamiętaj, że `Result` jest dostępny w funkcjach przy `{$mode objfpc}`, a `string` przy `{$H+}` to `AnsiString` przechowujący **UTF-8**.
- Nie używaj konstrukcji typowych wyłącznie dla nowszych wersji Delphi, jeśli nie kompilują się w FPC dostarczanym z lokalnym Lazarusem.

## Standardy LCL, UTF-8 i zarządzanie pamięcią
- W LCL teksty są zakodowane w **UTF-8**. Do operacji na ciągach znaków i ścieżkach plików używaj `LazUTF8` oraz `LazFileUtils` (np. `UTF8Length`, `FileExistsUTF8`, `AppendPathDelim`) zamiast przestarzałych funkcji ANSI.
- Zarządzaj pamięcią jawnie:
  - obiekty tworzone bez `Owner` (`nil`) lub klasy niebędące `TComponent` zwalniaj w blokach `try ... finally ... end;`,
  - komponentów tworzonych z `Owner` (np. `Self` formularza) nie zwalniaj ręcznie podwójnie, chyba że celowo usuwasz je dynamicznie wcześniej.

## Testy jednostkowe (`FPCUnit`)
- Testy pisz z użyciem **`FPCUnit`** (`fpcunit`, `testregistry`) jako klasy dziedziczące po `TTestCase` (z metodami w sekcji `published`) i rejestruj je przez `RegisterTest(...)` w sekcji `initialization`.
- Dla testów uruchamianych przez `agy` preferuj lub utrzymuj konsolowy runner (`consoletestrunner`), który można zbudować przez `lazbuild.exe` i uruchomić w terminalu flagami:
  `<test_runner.exe> --all --format=plain`
- Jeśli w projekcie istnieje projekt testowy `.lpi`, po wprowadzeniu zmian w logice lub testach skompiluj go i uruchom wszystkie testy, upewniając się, że przechodzą bez błędów i wycieków pamięci.
- Pamiętaj o sprzątaniu zasobów testowych w `TearDown` (oraz `SetUp` do inicjalizacji), aby testy były niezależne i powtarzalne.

## Spójność z IDE Lazarusa (`.pas`, `.lfm`, `.lpi`)
- Zachowuj pełną spójność między sekcją `published` klasy formularza w `.pas` a plikiem `.lfm` (nazwy komponentów, ich klasy i nazwy metod zdarzeń).
- Nie zmieniaj niepotrzebnie struktury pliku `.lpi`, jeśli nie dodajesz nowych unitów, pakietów ani opcji kompilatora.
- Pamiętaj, że użytkownik może mieć otwarte IDE Lazarusa — modyfikacje zapisuj czysto na dysku i informuj krótko, które pliki zostały zmienione.