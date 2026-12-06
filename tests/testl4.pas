unit TestL4;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  { TTestL4 }
  TTestL4 = class(TTestCase)
  private
    FL4C: TObject;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestRoundGrosze;
    procedure TestPotraceniaPensji;
    procedure TestPotraceniaDodatku;
    procedure TestZgodnoscKlasyIRekordu;
    procedure TestObliczMiesiac;
    procedure TestObliczZakresWielomiesieczny;
    procedure TestObliczZakresBledneDaty;
    procedure TestPoliczDniKalendarzoweZakresu;
    procedure TestObliczZakresMiesiecyZDniami;
    procedure TestObliczZakresMiesiecyZaDuzoDni;
  end;

implementation

uses
  L4;

procedure TTestL4.SetUp;
begin
  inherited SetUp;
  FL4C := TL4C.Create;
end;

procedure TTestL4.TearDown;
begin
  FreeAndNil(FL4C);
  inherited TearDown;
end;

procedure TTestL4.TestRoundGrosze;
begin
  AssertEquals('Zaokrąglenie w dół', 12.34, Double(RoundGrosze(12.344)), 0.0001);
  AssertEquals('Zaokrąglenie w górę od połowy', 12.35, Double(RoundGrosze(12.345)), 0.0001);
  AssertEquals('Zaokrąglenie ujemne od połowy', -12.35, Double(RoundGrosze(-12.345)), 0.0001);
  AssertEquals('Zaokrąglenie zera', 0.0, Double(RoundGrosze(0)), 0.0001);
end;

procedure TTestL4.TestPotraceniaPensji;
begin
  AssertEquals('Zero pensji', 0, Double(TL4R.ObliczPotraceniaPensji(0, 10)), 0.0001);
  AssertEquals('Ujemna pensja', 0, Double(TL4R.ObliczPotraceniaPensji(-1000, 5)), 0.0001);
  AssertEquals('Zero dni L4', 0, Double(TL4R.ObliczPotraceniaPensji(3000, 0)), 0.0001);
  AssertEquals('Ujemne dni L4', 0, Double(TL4R.ObliczPotraceniaPensji(3000, -3)), 0.0001);

  AssertEquals('10 dni L4 dla pensji 3000', 200.00, Double(TL4R.ObliczPotraceniaPensji(3000, 10)), 0.0001);
  AssertEquals('1 dzień L4 z zaokrągleniem w dół (5000)', 33.33, Double(TL4R.ObliczPotraceniaPensji(5000, 1)), 0.0001);
  AssertEquals('2 dni L4 z zaokrągleniem w górę (5000)', 66.67, Double(TL4R.ObliczPotraceniaPensji(5000, 2)), 0.0001);
  AssertEquals('Ograniczenie potrącenia pensji przy 31 dniach L4', 600.00, Double(TL4R.ObliczPotraceniaPensji(3000, 31)), 0.0001);
end;

procedure TTestL4.TestPotraceniaDodatku;
begin
  AssertEquals('Zero dodatku', 0, Double(TL4R.ObliczPotraceniaDodatku(0, 15)), 0.0001);
  AssertEquals('Ujemny dodatek', 0, Double(TL4R.ObliczPotraceniaDodatku(-500, 20)), 0.0001);
  AssertEquals('Zero dni L4', 0, Double(TL4R.ObliczPotraceniaDodatku(1500, 0)), 0.0001);

  AssertEquals('10 dni L4 dla dodatku 1500', 500.00, Double(TL4R.ObliczPotraceniaDodatku(1500, 10)), 0.0001);
  AssertEquals('Ograniczenie potrącenia dodatku przy 31 dniach L4', 1500.00, Double(TL4R.ObliczPotraceniaDodatku(1500, 31)), 0.0001);
end;

procedure TTestL4.TestZgodnoscKlasyIRekordu;
begin
  AssertTrue('Obiekt TL4C utworzony w SetUp', FL4C is TL4C);
  AssertEquals('TL4C i TL4R zgodne dla pensji',
    Double(TL4C.ObliczPotraceniaPensji(4500, 7)),
    Double(TL4R.ObliczPotraceniaPensji(4500, 7)), 0.0001);
  AssertEquals('TL4C i TL4R zgodne dla dodatku',
    Double(TL4C.ObliczPotraceniaDodatku(2500, 7)),
    Double(TL4R.ObliczPotraceniaDodatku(2500, 7)), 0.0001);
end;

procedure TTestL4.TestObliczMiesiac;
var
  Wynik: TL4MiesiacWynik;
begin
  Wynik := TL4R.ObliczMiesiac(6000, 1500, 10, 2026, 3);
  AssertEquals('Rok', 2026, Wynik.Rok);
  AssertEquals('Miesiąc', 3, Wynik.Miesiac);
  AssertEquals('Dni L4', 10, Wynik.DniL4);
  AssertEquals('Potrącenie pensji', 400.00, Double(Wynik.PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Potrącenie dodatku', 500.00, Double(Wynik.DodatekPotracenieBrutto), 0.0001);
  // Pensja po potrąceniu 5600 -> I próg: PIT 372 + zdr 504 = 876 -> netto 4724; II próg: PIT 1492 + zdr 504 = 1996 -> netto 3604
  AssertEquals('Pensja netto I próg', 4724.00, Double(Wynik.PensjaNetto1Prog), 0.0001);
  AssertEquals('Pensja netto II próg', 3604.00, Double(Wynik.PensjaNetto2Prog), 0.0001);
  // Dodatek po potrąceniu 1000 -> I próg: PIT 120 + zdr 90 = 210 -> netto 790; II próg: PIT 320 + zdr 90 = 410 -> netto 590
  AssertEquals('Dodatek netto I próg', 790.00, Double(Wynik.DodatekNetto1Prog), 0.0001);
  AssertEquals('Dodatek netto II próg', 590.00, Double(Wynik.DodatekNetto2Prog), 0.0001);
  AssertEquals('Razem netto I próg', 5514.00, Double(Wynik.RazemNetto1Prog), 0.0001);
  AssertEquals('Razem netto II próg', 4194.00, Double(Wynik.RazemNetto2Prog), 0.0001);
end;

procedure TTestL4.TestObliczZakresWielomiesieczny;
var
  Zakres: TL4ZakresWynik;
begin
  // 2026-12-15 .. 2027-02-10 => grudzień (17 dni), styczeń (31 dni), luty (10 dni)
  Zakres := TL4R.ObliczZakres(3000, 1500, EncodeDate(2026, 12, 15), EncodeDate(2027, 2, 10));
  AssertEquals('Liczba miesięcy', 3, Zakres.LiczbaMiesiecy);
  AssertEquals('Łącznie dni L4', 58, Zakres.LacznieDniL4);
  AssertEquals('Długość tablicy miesięcy', 3, Length(Zakres.Miesiace));

  // Grudzień 2026: 17 dni -> pensja 3000*0.2/30*17 = 340, dodatek 1500/30*17 = 850
  AssertEquals('Miesiąc 0 rok', 2026, Zakres.Miesiace[0].Rok);
  AssertEquals('Miesiąc 0 mies', 12, Zakres.Miesiace[0].Miesiac);
  AssertEquals('Miesiąc 0 dni', 17, Zakres.Miesiace[0].DniL4);
  AssertEquals('Miesiąc 0 potr. pensji', 340.00, Double(Zakres.Miesiace[0].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Miesiąc 0 potr. dodatku', 850.00, Double(Zakres.Miesiace[0].DodatekPotracenieBrutto), 0.0001);

  // Styczeń 2027: 31 dni -> ograniczone do max 600 i 1500
  AssertEquals('Miesiąc 1 rok', 2027, Zakres.Miesiace[1].Rok);
  AssertEquals('Miesiąc 1 mies', 1, Zakres.Miesiace[1].Miesiac);
  AssertEquals('Miesiąc 1 dni', 31, Zakres.Miesiace[1].DniL4);
  AssertEquals('Miesiąc 1 potr. pensji (limit)', 600.00, Double(Zakres.Miesiace[1].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Miesiąc 1 potr. dodatku (limit)', 1500.00, Double(Zakres.Miesiace[1].DodatekPotracenieBrutto), 0.0001);

  // Luty 2027: 10 dni -> pensja 200, dodatek 500
  AssertEquals('Miesiąc 2 rok', 2027, Zakres.Miesiace[2].Rok);
  AssertEquals('Miesiąc 2 mies', 2, Zakres.Miesiace[2].Miesiac);
  AssertEquals('Miesiąc 2 dni', 10, Zakres.Miesiace[2].DniL4);
  AssertEquals('Miesiąc 2 potr. pensji', 200.00, Double(Zakres.Miesiace[2].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Miesiąc 2 potr. dodatku', 500.00, Double(Zakres.Miesiace[2].DodatekPotracenieBrutto), 0.0001);

  // Sumy za zakres
  AssertEquals('Suma potr. pensji', 1140.00, Double(Zakres.SumaPotraceniePensjiBrutto), 0.0001);
  AssertEquals('Suma potr. dodatku', 2850.00, Double(Zakres.SumaPotracenieDodatkuBrutto), 0.0001);
  AssertEquals('Spójność sumy razem netto I próg',
    Double(Zakres.SumaPensjaNetto1Prog + Zakres.SumaDodatekNetto1Prog),
    Double(Zakres.SumaRazemNetto1Prog), 0.0001);
  AssertEquals('Spójność sumy razem netto II próg',
    Double(Zakres.SumaPensjaNetto2Prog + Zakres.SumaDodatekNetto2Prog),
    Double(Zakres.SumaRazemNetto2Prog), 0.0001);
end;

procedure TTestL4.TestObliczZakresBledneDaty;
var
  WyjatekRzucony: Boolean;
begin
  WyjatekRzucony := False;
  try
    TL4R.ObliczZakres(3000, 0, EncodeDate(2026, 5, 10), EncodeDate(2026, 5, 1));
  except
    on E: EArgumentException do
      WyjatekRzucony := True;
  end;
  AssertTrue('Błędny zakres dat powinien rzucić EArgumentException', WyjatekRzucony);
end;

procedure TTestL4.TestPoliczDniKalendarzoweZakresu;
begin
  AssertEquals('Ten sam dzień daje 1 dzień', 1,
    TL4R.PoliczDniKalendarzoweZakresu(EncodeDate(2026, 3, 15), EncodeDate(2026, 3, 15)));
  AssertEquals('Zakres 15.03..10.05 daje 57 dni', 57,
    TL4R.PoliczDniKalendarzoweZakresu(EncodeDate(2026, 3, 15), EncodeDate(2026, 5, 10)));
  AssertEquals('Suma dni luty-marzec 2026 (28+31)', 59,
    TL4R.SumaDniKalendarzowychMiesiecy(2026, 2, 2026, 3));
end;

procedure TTestL4.TestObliczZakresMiesiecyZDniami;
var
  Zakres: TL4ZakresWynik;
begin
  // Zakres 2026-03..2026-05 (92 dni pojemności), 45 dni L4 -> 31 + 14 + 0
  Zakres := TL4R.ObliczZakresMiesiecy(3000, 1500, 2026, 3, 2026, 5, 45);
  AssertEquals('Liczba miesięcy', 3, Zakres.LiczbaMiesiecy);
  AssertEquals('Łącznie dni L4', 45, Zakres.LacznieDniL4);
  AssertEquals('Marzec dni L4', 31, Zakres.Miesiace[0].DniL4);
  AssertEquals('Kwiecień dni L4', 14, Zakres.Miesiace[1].DniL4);
  AssertEquals('Maj dni L4', 0, Zakres.Miesiace[2].DniL4);

  // Marzec (31 dni -> limit): potr. pensji 600, dodatku 1500
  AssertEquals('Marzec potr. pensji', 600.00, Double(Zakres.Miesiace[0].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Marzec potr. dodatku', 1500.00, Double(Zakres.Miesiace[0].DodatekPotracenieBrutto), 0.0001);
  // Kwiecień (14 dni): pensja 3000*0.2/30*14 = 280, dodatek 1500/30*14 = 700
  AssertEquals('Kwiecień potr. pensji', 280.00, Double(Zakres.Miesiace[1].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Kwiecień potr. dodatku', 700.00, Double(Zakres.Miesiace[1].DodatekPotracenieBrutto), 0.0001);
  // Maj (0 dni): brak potrąceń, pełna pensja
  AssertEquals('Maj potr. pensji', 0.00, Double(Zakres.Miesiace[2].PensjaPotracenieBrutto), 0.0001);
  AssertEquals('Maj potr. dodatku', 0.00, Double(Zakres.Miesiace[2].DodatekPotracenieBrutto), 0.0001);

  AssertEquals('Suma potr. pensji', 880.00, Double(Zakres.SumaPotraceniePensjiBrutto), 0.0001);
  AssertEquals('Suma potr. dodatku', 2200.00, Double(Zakres.SumaPotracenieDodatkuBrutto), 0.0001);
end;

procedure TTestL4.TestObliczZakresMiesiecyZaDuzoDni;
var
  WyjatekRzucony: Boolean;
begin
  WyjatekRzucony := False;
  try
    // Luty 2026 ma 28 dni, 29 powinno rzucić wyjątek
    TL4R.ObliczZakresMiesiecy(3000, 0, 2026, 2, 2026, 2, 29);
  except
    on E: EArgumentException do
      WyjatekRzucony := True;
  end;
  AssertTrue('Przekroczenie liczby dni w zakresie miesięcy powinno rzucić EArgumentException', WyjatekRzucony);
end;

initialization
  RegisterTest(TTestL4);

end.
