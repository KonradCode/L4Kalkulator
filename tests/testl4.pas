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

initialization
  RegisterTest(TTestL4);

end.
