unit TestPodatek;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, podatek;

type
  { TTestPodatek }
  TTestPodatek = class(TTestCase)
  private
    FPodatek: TPodatek;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestZaokraglijPodatek;
    procedure TestParsowanieKwotPL;
    procedure TestPodatkiStalaStawka;
    procedure TestPodatkiDodatku;
    procedure TestTylkoPodatek;
    procedure TestPodatkiZProgiem;
  end;

implementation

procedure TTestPodatek.SetUp;
begin
  inherited SetUp;
  FPodatek := TPodatek.Create;
end;

procedure TTestPodatek.TearDown;
begin
  FreeAndNil(FPodatek);
  inherited TearDown;
end;

procedure TTestPodatek.TestZaokraglijPodatek;
begin
  AssertEquals('Zaokrąglenie 2.49 -> 2', 2, TPodatek.ZaokraglijPodatek(2.49));
  AssertEquals('Zaokrąglenie 2.50 -> 3', 3, TPodatek.ZaokraglijPodatek(2.50));
  AssertEquals('Zaokrąglenie -2.50 -> -3', -3, TPodatek.ZaokraglijPodatek(-2.50));
end;

procedure TTestPodatek.TestParsowanieKwotPL;
var
  Val: Currency;
begin
  AssertTrue('Parsowanie z kropką', TryStrToCurrPL('1234.56', Val));
  AssertEquals('Wartość z kropką', 1234.56, Double(Val), 0.0001);

  AssertTrue('Parsowanie z przecinkiem', TryStrToCurrPL('1234,56', Val));
  AssertEquals('Wartość z przecinkiem', 1234.56, Double(Val), 0.0001);

  AssertTrue('Parsowanie ze spacjami', TryStrToCurrPL('  100  ', Val));
  AssertEquals('Wartość ze spacjami', 100.0, Double(Val), 0.0001);

  AssertFalse('Pusty tekst zwraca False', TryStrToCurrPL('   ', Val));
  AssertEquals('Domyślna wartość dla pustego tekstu', 42.0, Double(StrToCurrPL('', 42)), 0.0001);
  AssertEquals('Domyślna wartość dla błędnego tekstu', 99.0, Double(StrToCurrPL('abc', 99)), 0.0001);
end;

procedure TTestPodatek.TestPodatkiStalaStawka;
begin
  AssertEquals('Brak podatku dla 0', 0, Double(TPodatek.ObliczPodatki1ProgMiesiac(0)), 0.0001);
  AssertEquals('Brak podatku dla kwoty ujemnej', 0, Double(TPodatek.ObliczPodatki1ProgMiesiac(-500)), 0.0001);

  AssertEquals('I próg 5000 brutto (PIT 300 + zdrowotna 450)',
    750.00, Double(TPodatek.ObliczPodatki1ProgMiesiac(5000)), 0.0001);
  AssertEquals('I próg 2000 brutto (PIT wyzerowany kwotą wolną, tylko zdrowotna 180)',
    180.00, Double(TPodatek.ObliczPodatki1ProgMiesiac(2000)), 0.0001);
  AssertEquals('II próg 5000 brutto (PIT 1300 + zdrowotna 450)',
    1750.00, Double(TPodatek.ObliczPodatki2ProgMiesiac(5000)), 0.0001);
end;

procedure TTestPodatek.TestPodatkiDodatku;
begin
  AssertEquals('Dodatek I próg 1500 (bez kwoty wolnej: 180 + 135)',
    315.00, Double(TPodatek.ObliczPodatkiDodatku1ProgMiesiac(1500)), 0.0001);
  AssertEquals('Dodatek II próg 1500 (bez kwoty wolnej: 480 + 135)',
    615.00, Double(TPodatek.ObliczPodatkiDodatku2ProgMiesiac(1500)), 0.0001);
end;

procedure TTestPodatek.TestTylkoPodatek;
begin
  AssertEquals('Tylko PIT I próg 1000', 120.00, Double(TPodatek.ObliczTylkoPodatek1ProgMiesiac(1000)), 0.0001);
  AssertEquals('Tylko PIT II próg 1000', 320.00, Double(TPodatek.ObliczTylkoPodatek2ProgMiesiac(1000)), 0.0001);
  AssertEquals('Tylko PIT z progiem poniżej limitu (5000 / 60000)',
    300.00, Double(TPodatek.ObliczTylkoPodatekMiesiac(5000, 60000)), 0.0001);
end;

procedure TTestPodatek.TestPodatkiZProgiem;
begin
  AssertEquals('Instancja TPodatek w I progu (5000 / 60000)',
    750.00, Double(FPodatek.ObliczNaleznosciMiesiac(5000, 60000)), 0.0001);
  AssertEquals('Metoda klasowa w II progu (12000 / 144000)',
    2620.00, Double(TPodatek.ObliczPodatkiMiesiac(12000, 144000)), 0.0001);
  AssertEquals('Przekroczony próg roczny przy niskiej pensji miesięcznej (5000 / 144000)',
    750.00, Double(TPodatek.ObliczPodatkiMiesiac(5000, 144000)), 0.0001);
  AssertEquals('Przekroczony próg roczny na granicy progu miesięcznego (10000 / 144000)',
    1800.00, Double(TPodatek.ObliczPodatkiMiesiac(10000, 144000)), 0.0001);
  AssertEquals('Przekroczony próg roczny przy PIT wyzerowanym kwotą wolną (1000 / 144000)',
    90.00, Double(TPodatek.ObliczPodatkiMiesiac(1000, 144000)), 0.0001);
end;

initialization
  RegisterTest(TTestPodatek);

end.
