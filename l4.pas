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
  end;

function RoundGrosze(Value: Double): Currency;

implementation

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

end.
