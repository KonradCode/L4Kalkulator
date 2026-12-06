unit L4;

{$mode ObjFPC}{$H+}
{$modeswitch advancedrecords}
interface

uses
  Classes, SysUtils;

type

  { TL4C - klasa }
  TL4C = class
  public
  const
    WSPOLCZYNNIK_POTRACENIA_PENSJI = 0.2;
    WSPOLCZYNNIK_POTRACENIA_DODATKU = 1;
    PRZELICZNIK_DZIEN = 30;

    constructor Create;
    procedure Clear;
    class function ObliczPotraceniaPensji(APensjaBrutto: currency;
      AdniL4: integer): currency;
    class function ObliczPotraceniaDodatku(ADodtek: currency;
      AdniL4: integer): currency;
  end;

  { TL4MiesiacWynik - wynik rozliczenia pojedynczego miesiąca }
  TL4MiesiacWynik = record
    Rok: integer;
    Miesiac: integer;
    DniL4: integer;
    PensjaPotracenieBrutto: currency;
    DodatekPotracenieBrutto: currency;
    PensjaNetto1Prog: currency;
    PensjaNetto2Prog: currency;
    DodatekNetto1Prog: currency;
    DodatekNetto2Prog: currency;
    RazemNetto1Prog: currency;
    RazemNetto2Prog: currency;
  end;

  { TL4ZakresWynik - wynik rozliczenia zakresu dat L4 }
  TL4ZakresWynik = record
    LiczbaMiesiecy: integer;
    LacznieDniL4: integer;
    SumaPotraceniePensjiBrutto: currency;
    SumaPotracenieDodatkuBrutto: currency;
    SumaPensjaNetto1Prog: currency;
    SumaPensjaNetto2Prog: currency;
    SumaDodatekNetto1Prog: currency;
    SumaDodatekNetto2Prog: currency;
    SumaRazemNetto1Prog: currency;
    SumaRazemNetto2Prog: currency;
    Miesiace: array of TL4MiesiacWynik;
  end;

  { TL4R - rekord }
  TL4R = record
  public
  const
    WSPOLCZYNNIK_POTRACENIA_PENSJI = 0.2;
    WSPOLCZYNNIK_POTRACENIA_DODATKU = 1;
    PRZELICZNIK_DZIEN = 30;

    class function ObliczPotraceniaPensji(APensjaBrutto: currency;
      AdniL4: integer): currency; static;
    class function ObliczPotraceniaDodatku(ADodtek: currency;
      AdniL4: integer): currency; static;
    class function ObliczMiesiac(APensjaBrutto, ADodatekBrutto: currency;
      ADniL4: integer; ARok: integer = 0; AMiesiac: integer = 0): TL4MiesiacWynik; static;
    class function ObliczZakres(APensjaBrutto, ADodatekBrutto: currency;
      ADataOd, ADataDo: TDateTime): TL4ZakresWynik; static;
    class function ObliczZakresMiesiecy(APensjaBrutto, ADodatekBrutto: currency;
      ARokOd, AMiesOd, ARokDo, AMiesDo, ADniL4: integer): TL4ZakresWynik; static;
    class function PoliczDniKalendarzoweZakresu(ADataOd, ADataDo: TDateTime): integer; static;
    class function SumaDniKalendarzowychMiesiecy(ARokOd, AMiesOd,
      ARokDo, AMiesDo: integer): integer; static;
  end;

function RoundGrosze(Value: Double): Currency;

implementation

uses
  DateUtils, podatek;

function RoundGrosze(Value: Double): Currency;
var
  Scaled: Double;
  Grosze: Int64;
begin
  Scaled := Value * 100.0;
  if Scaled >= 0 then
  begin
    if Frac(Scaled) >= 0.5 then
      Grosze := Trunc(Scaled) + 1
    else
      Grosze := Trunc(Scaled);
  end
  else
  begin
    if Frac(Scaled) <= -0.5 then
      Grosze := Trunc(Scaled) - 1
    else
      Grosze := Trunc(Scaled);
  end;
  Result := Grosze / 100.0;
end;

function ObliczPotracenieWspolne(AKwota, AWspolczynnik: currency;
  ADniL4: integer): currency;
var
  potracenie, maksPotracenie: currency;
begin
  if (AKwota <= 0) or (ADniL4 <= 0) then
    Exit(0);

  potracenie := RoundGrosze(((AKwota * AWspolczynnik) / TL4C.PRZELICZNIK_DZIEN) * ADniL4);
  maksPotracenie := RoundGrosze(AKwota * AWspolczynnik);
  if potracenie > maksPotracenie then
    potracenie := maksPotracenie;
  Result := potracenie;
end;

{ TL4C }

constructor TL4C.Create;
begin
end;

procedure TL4C.Clear;
begin
end;

class function TL4C.ObliczPotraceniaPensji(APensjaBrutto: currency;
  AdniL4: integer): currency;
begin
  Result := ObliczPotracenieWspolne(APensjaBrutto, WSPOLCZYNNIK_POTRACENIA_PENSJI, AdniL4);
end;

class function TL4C.ObliczPotraceniaDodatku(ADodtek: currency;
  AdniL4: integer): currency;
begin
  Result := ObliczPotracenieWspolne(ADodtek, WSPOLCZYNNIK_POTRACENIA_DODATKU, AdniL4);
end;

{ TL4R }

class function TL4R.ObliczPotraceniaPensji(APensjaBrutto: currency;
  AdniL4: integer): currency;
begin
  Result := ObliczPotracenieWspolne(APensjaBrutto, WSPOLCZYNNIK_POTRACENIA_PENSJI, AdniL4);
end;

class function TL4R.ObliczPotraceniaDodatku(ADodtek: currency;
  AdniL4: integer): currency;
begin
  Result := ObliczPotracenieWspolne(ADodtek, WSPOLCZYNNIK_POTRACENIA_DODATKU, AdniL4);
end;

class function TL4R.ObliczMiesiac(APensjaBrutto, ADodatekBrutto: currency;
  ADniL4: integer; ARok: integer; AMiesiac: integer): TL4MiesiacWynik;
var
  pensjaPoPotraceniu, dodatekPoPotraceniu: currency;
begin
  Result := Default(TL4MiesiacWynik);
  Result.Rok := ARok;
  Result.Miesiac := AMiesiac;
  Result.DniL4 := ADniL4;

  Result.PensjaPotracenieBrutto := ObliczPotraceniaPensji(APensjaBrutto, ADniL4);
  Result.DodatekPotracenieBrutto := ObliczPotraceniaDodatku(ADodatekBrutto, ADniL4);

  pensjaPoPotraceniu := APensjaBrutto - Result.PensjaPotracenieBrutto;
  if pensjaPoPotraceniu > 0 then
  begin
    Result.PensjaNetto1Prog :=
      pensjaPoPotraceniu - TPodatek.ObliczPodatki1ProgMiesiac(pensjaPoPotraceniu);
    Result.PensjaNetto2Prog :=
      pensjaPoPotraceniu - TPodatek.ObliczPodatki2ProgMiesiac(pensjaPoPotraceniu);
  end;

  dodatekPoPotraceniu := ADodatekBrutto - Result.DodatekPotracenieBrutto;
  if dodatekPoPotraceniu > 0 then
  begin
    Result.DodatekNetto1Prog :=
      dodatekPoPotraceniu - TPodatek.ObliczPodatkiDodatku1ProgMiesiac(dodatekPoPotraceniu);
    Result.DodatekNetto2Prog :=
      dodatekPoPotraceniu - TPodatek.ObliczPodatkiDodatku2ProgMiesiac(dodatekPoPotraceniu);
  end;

  Result.RazemNetto1Prog := Result.PensjaNetto1Prog + Result.DodatekNetto1Prog;
  Result.RazemNetto2Prog := Result.PensjaNetto2Prog + Result.DodatekNetto2Prog;
end;

procedure DodajMiesiacDoZakresu(var AZakres: TL4ZakresWynik;
  const AMiesiac: TL4MiesiacWynik);
begin
  AZakres.LacznieDniL4 := AZakres.LacznieDniL4 + AMiesiac.DniL4;
  AZakres.SumaPotraceniePensjiBrutto :=
    AZakres.SumaPotraceniePensjiBrutto + AMiesiac.PensjaPotracenieBrutto;
  AZakres.SumaPotracenieDodatkuBrutto :=
    AZakres.SumaPotracenieDodatkuBrutto + AMiesiac.DodatekPotracenieBrutto;
  AZakres.SumaPensjaNetto1Prog := AZakres.SumaPensjaNetto1Prog + AMiesiac.PensjaNetto1Prog;
  AZakres.SumaPensjaNetto2Prog := AZakres.SumaPensjaNetto2Prog + AMiesiac.PensjaNetto2Prog;
  AZakres.SumaDodatekNetto1Prog := AZakres.SumaDodatekNetto1Prog + AMiesiac.DodatekNetto1Prog;
  AZakres.SumaDodatekNetto2Prog := AZakres.SumaDodatekNetto2Prog + AMiesiac.DodatekNetto2Prog;
  AZakres.SumaRazemNetto1Prog := AZakres.SumaRazemNetto1Prog + AMiesiac.RazemNetto1Prog;
  AZakres.SumaRazemNetto2Prog := AZakres.SumaRazemNetto2Prog + AMiesiac.RazemNetto2Prog;
end;

procedure PrzejdzDoNastepnegoMiesiaca(var ARok, AMiesiac: integer);
begin
  Inc(AMiesiac);
  if AMiesiac > 12 then
  begin
    AMiesiac := 1;
    Inc(ARok);
  end;
end;

class function TL4R.PoliczDniKalendarzoweZakresu(ADataOd, ADataDo: TDateTime): integer;
var
  dataOd, dataDo: TDateTime;
begin
  dataOd := DateOf(ADataOd);
  dataDo := DateOf(ADataDo);
  if dataOd > dataDo then
    raise EArgumentException.Create('Data początkowa nie może być późniejsza niż data końcowa.');
  Result := Trunc(dataDo) - Trunc(dataOd) + 1;
end;

class function TL4R.SumaDniKalendarzowychMiesiecy(ARokOd, AMiesOd,
  ARokDo, AMiesDo: integer): integer;
var
  liczbaMies, idx, rok, mies: integer;
begin
  if (AMiesOd < 1) or (AMiesOd > 12) or (AMiesDo < 1) or (AMiesDo > 12) then
    raise EArgumentException.Create('Miesiąc musi należeć do zakresu 1–12.');
  if (ARokOd > ARokDo) or ((ARokOd = ARokDo) and (AMiesOd > AMiesDo)) then
    raise EArgumentException.Create('Miesiąc początkowy nie może być późniejszy niż końcowy.');

  Result := 0;
  liczbaMies := (ARokDo - ARokOd) * 12 + (AMiesDo - AMiesOd) + 1;
  rok := ARokOd;
  mies := AMiesOd;
  for idx := 0 to liczbaMies - 1 do
  begin
    Result := Result + DaysInAMonth(rok, mies);
    PrzejdzDoNastepnegoMiesiaca(rok, mies);
  end;
end;

class function TL4R.ObliczZakres(APensjaBrutto, ADodatekBrutto: currency;
  ADataOd, ADataDo: TDateTime): TL4ZakresWynik;
var
  dataOd, dataDo, poczMies, konMies, odWMies, doWMies: TDateTime;
  rokOd, miesOd, dzienOd, rokDo, miesDo, dzienDo: Word;
  rok, mies, idx, dniL4: integer;
  wynikMies: TL4MiesiacWynik;
begin
  dataOd := DateOf(ADataOd);
  dataDo := DateOf(ADataDo);
  if dataOd > dataDo then
    raise EArgumentException.Create('Data początkowa nie może być późniejsza niż data końcowa.');

  Result := Default(TL4ZakresWynik);
  DecodeDate(dataOd, rokOd, miesOd, dzienOd);
  DecodeDate(dataDo, rokDo, miesDo, dzienDo);

  Result.LiczbaMiesiecy := (integer(rokDo) - integer(rokOd)) * 12 +
    (integer(miesDo) - integer(miesOd)) + 1;
  SetLength(Result.Miesiace, Result.LiczbaMiesiecy);

  rok := rokOd;
  mies := miesOd;
  for idx := 0 to Result.LiczbaMiesiecy - 1 do
  begin
    poczMies := EncodeDate(rok, mies, 1);
    konMies := EncodeDate(rok, mies, DaysInAMonth(rok, mies));

    if dataOd > poczMies then
      odWMies := dataOd
    else
      odWMies := poczMies;

    if dataDo < konMies then
      doWMies := dataDo
    else
      doWMies := konMies;

    dniL4 := Trunc(doWMies) - Trunc(odWMies) + 1;
    wynikMies := ObliczMiesiac(APensjaBrutto, ADodatekBrutto, dniL4, rok, mies);
    Result.Miesiace[idx] := wynikMies;
    DodajMiesiacDoZakresu(Result, wynikMies);
    PrzejdzDoNastepnegoMiesiaca(rok, mies);
  end;
end;

class function TL4R.ObliczZakresMiesiecy(APensjaBrutto, ADodatekBrutto: currency;
  ARokOd, AMiesOd, ARokDo, AMiesDo, ADniL4: integer): TL4ZakresWynik;
var
  maksDni, pozostaleDni, rok, mies, idx, dniWMiesiacu, dniL4: integer;
  wynikMies: TL4MiesiacWynik;
begin
  if ADniL4 < 0 then
    raise EArgumentException.Create('Ilość dni L4 nie może być ujemna.');

  maksDni := SumaDniKalendarzowychMiesiecy(ARokOd, AMiesOd, ARokDo, AMiesDo);
  if ADniL4 > maksDni then
    raise EArgumentException.CreateFmt(
      'Ilość dni L4 (%d) przekracza liczbę dni w wybranym zakresie miesięcy (%d).',
      [ADniL4, maksDni]);

  Result := Default(TL4ZakresWynik);
  Result.LiczbaMiesiecy := (ARokDo - ARokOd) * 12 + (AMiesDo - AMiesOd) + 1;
  SetLength(Result.Miesiace, Result.LiczbaMiesiecy);

  pozostaleDni := ADniL4;
  rok := ARokOd;
  mies := AMiesOd;
  for idx := 0 to Result.LiczbaMiesiecy - 1 do
  begin
    dniWMiesiacu := DaysInAMonth(rok, mies);
    if pozostaleDni > dniWMiesiacu then
      dniL4 := dniWMiesiacu
    else
      dniL4 := pozostaleDni;
    Dec(pozostaleDni, dniL4);

    wynikMies := ObliczMiesiac(APensjaBrutto, ADodatekBrutto, dniL4, rok, mies);
    Result.Miesiace[idx] := wynikMies;
    DodajMiesiacDoZakresu(Result, wynikMies);
    PrzejdzDoNastepnegoMiesiaca(rok, mies);
  end;
end;

end.
