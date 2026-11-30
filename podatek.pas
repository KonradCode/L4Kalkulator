unit podatek;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

type

  { TPodatek }

  TPodatek = class

  private

  type
    TPodatekParametry = record
      Rok: string;
      KwotaWolna: currency;
      ZdrowotnaProcent: currency;
      ZdrowotnaOdliczalnaProcent: currency;
      PodatekProg1Procent: currency;
      ProgKwota: currency;
      PodatekProg2Procent: currency;
    end;

  const
    GROSZE = 100;
    MIESIECY_W_ROKU = 12;

    PODATEK_2022: TPodatekParametry = (
      Rok: '2022';
      KwotaWolna: 3600;
      ZdrowotnaProcent: 9;
      ZdrowotnaOdliczalnaProcent: 0;
      PodatekProg1Procent: 12;
      ProgKwota: 120000;
      PodatekProg2Procent: 32
    );

  var
    fPodatekBiezacy: TPodatekParametry;

    class function ObliczNaleznosciZPodstawy(const Parametry: TPodatekParametry;
      ABrutto, AZaliczkaPITPrzedZdrowotna: currency;
      UwzglednijZdrowotna: Boolean): currency;
    class function ObliczNaleznosciStalaStawka(const Parametry: TPodatekParametry;
      ABrutto, AStawkaPITProcent: currency;
      UzyjKwotyWolnej, UwzglednijZdrowotna: Boolean): currency;
    class function ObliczNaleznosciZProgiem(const Parametry: TPodatekParametry;
      ABrutto, ABruttoRok: currency; UwzglednijZdrowotna: Boolean): currency;

  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;

    function ObliczNaleznosciMiesiac(ABrutto, ABruttoRok: currency): currency;

    class function ObliczPodatkiMiesiac(ABrutto, ABruttoRok: currency): currency;
    class function ObliczPodatki1ProgMiesiac(ABrutto: currency): currency;
    class function ObliczPodatki2ProgMiesiac(ABrutto: currency): currency;

    // Należności dla świadczenia dodatkowego (bez ponownej kwoty wolnej, ze składką zdrowotną 9%)
    class function ObliczPodatkiDodatku1ProgMiesiac(ABrutto: currency): currency;
    class function ObliczPodatkiDodatku2ProgMiesiac(ABrutto: currency): currency;

    class function ObliczTylkoPodatekMiesiac(ABrutto, ABruttoRok: currency): currency;
    class function ObliczTylkoPodatek1ProgMiesiac(ABrutto: currency): currency;
    class function ObliczTylkoPodatek2ProgMiesiac(ABrutto: currency): currency;

    class function ZaokraglijPodatek(Value: double): integer; static;
  end;

function TryStrToCurrPL(const S: string; out Value: Currency): Boolean;
function StrToCurrPL(const S: string; const DefaultValue: Currency = 0): Currency;

implementation

function TryStrToCurrPL(const S: string; out Value: Currency): Boolean;
var
  Normalized: string;
begin
  Normalized := Trim(S);
  if Normalized = '' then
  begin
    Value := 0;
    Exit(False);
  end;
  Normalized := StringReplace(Normalized, '.', DefaultFormatSettings.DecimalSeparator, [rfReplaceAll]);
  Normalized := StringReplace(Normalized, ',', DefaultFormatSettings.DecimalSeparator, [rfReplaceAll]);
  Result := TryStrToCurr(Normalized, Value);
end;

function StrToCurrPL(const S: string; const DefaultValue: Currency): Currency;
begin
  if not TryStrToCurrPL(S, Result) then
    Result := DefaultValue;
end;

{ TPodatek }

constructor TPodatek.Create;
begin
  inherited;
  fPodatekBiezacy := PODATEK_2022;
end;

destructor TPodatek.Destroy;
begin
  inherited;
end;

procedure TPodatek.Clear;
begin
  fPodatekBiezacy := PODATEK_2022;
end;

class function TPodatek.ZaokraglijPodatek(Value: double): integer;
begin
  if Value >= 0 then
  begin
    if Frac(Value) >= 0.5 then
      Result := Trunc(Value) + 1
    else
      Result := Trunc(Value);
  end
  else
  begin
    if Frac(Value) <= -0.5 then
      Result := Trunc(Value) - 1
    else
      Result := Trunc(Value);
  end;
end;

class function TPodatek.ObliczNaleznosciZPodstawy(const Parametry: TPodatekParametry;
  ABrutto, AZaliczkaPITPrzedZdrowotna: currency;
  UwzglednijZdrowotna: Boolean): currency;
var
  zaliczkaPIT, skladkaZdrowotna, skladkaZdrowotnaOdliczalna: currency;
begin
  zaliczkaPIT := AZaliczkaPITPrzedZdrowotna;
  if zaliczkaPIT < 0 then
    zaliczkaPIT := 0;

  if UwzglednijZdrowotna then
  begin
    skladkaZdrowotnaOdliczalna :=
      ZaokraglijPodatek(ABrutto * Parametry.ZdrowotnaOdliczalnaProcent) / GROSZE;
    zaliczkaPIT := zaliczkaPIT - skladkaZdrowotnaOdliczalna;
    if zaliczkaPIT < 0 then
      zaliczkaPIT := 0;
    skladkaZdrowotna :=
      ZaokraglijPodatek(ABrutto * Parametry.ZdrowotnaProcent) / GROSZE;
  end
  else
    skladkaZdrowotna := 0;

  Result := zaliczkaPIT + skladkaZdrowotna;
end;

class function TPodatek.ObliczNaleznosciStalaStawka(
  const Parametry: TPodatekParametry; ABrutto, AStawkaPITProcent: currency;
  UzyjKwotyWolnej, UwzglednijZdrowotna: Boolean): currency;
var
  podstawaOpodatkowania, kwotaWolnaMiesiac, zaliczkaPIT: currency;
begin
  if ABrutto <= 0 then
    Exit(0);

  podstawaOpodatkowania := ZaokraglijPodatek(ABrutto);
  if UzyjKwotyWolnej then
    kwotaWolnaMiesiac := Parametry.KwotaWolna / MIESIECY_W_ROKU
  else
    kwotaWolnaMiesiac := 0;

  zaliczkaPIT := ZaokraglijPodatek((podstawaOpodatkowania * AStawkaPITProcent) / GROSZE - kwotaWolnaMiesiac);
  Result := ObliczNaleznosciZPodstawy(Parametry, ABrutto, zaliczkaPIT, UwzglednijZdrowotna);
end;

class function TPodatek.ObliczNaleznosciZProgiem(const Parametry: TPodatekParametry;
  ABrutto, ABruttoRok: currency; UwzglednijZdrowotna: Boolean): currency;
var
  kwotaProguMiesiac, podstawaOpodatkowania, kwotaWolnaMiesiac, zaliczkaPIT: currency;
begin
  if ABrutto <= 0 then
    Exit(0);

  kwotaWolnaMiesiac := Parametry.KwotaWolna / MIESIECY_W_ROKU;
  podstawaOpodatkowania := ZaokraglijPodatek(ABrutto);
  kwotaProguMiesiac := Parametry.ProgKwota / MIESIECY_W_ROKU;

  if (ABruttoRok <= Parametry.ProgKwota) or (podstawaOpodatkowania <= kwotaProguMiesiac) then
    zaliczkaPIT := ZaokraglijPodatek(
      (podstawaOpodatkowania * Parametry.PodatekProg1Procent) / GROSZE - kwotaWolnaMiesiac)
  else
    zaliczkaPIT := ZaokraglijPodatek(
      ((kwotaProguMiesiac * Parametry.PodatekProg1Procent) / GROSZE) +
      ((podstawaOpodatkowania - kwotaProguMiesiac) * Parametry.PodatekProg2Procent) / GROSZE -
      kwotaWolnaMiesiac);

  Result := ObliczNaleznosciZPodstawy(Parametry, ABrutto, zaliczkaPIT, UwzglednijZdrowotna);
end;

function TPodatek.ObliczNaleznosciMiesiac(ABrutto, ABruttoRok: currency): currency;
begin
  Result := ObliczNaleznosciZProgiem(fPodatekBiezacy, ABrutto, ABruttoRok, True);
end;

class function TPodatek.ObliczPodatkiMiesiac(ABrutto, ABruttoRok: currency): currency;
begin
  Result := ObliczNaleznosciZProgiem(PODATEK_2022, ABrutto, ABruttoRok, True);
end;

class function TPodatek.ObliczPodatki1ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg1Procent, True, True);
end;

class function TPodatek.ObliczPodatki2ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg2Procent, True, True);
end;

class function TPodatek.ObliczPodatkiDodatku1ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg1Procent, False, True);
end;

class function TPodatek.ObliczPodatkiDodatku2ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg2Procent, False, True);
end;

class function TPodatek.ObliczTylkoPodatekMiesiac(ABrutto, ABruttoRok: currency): currency;
begin
  Result := ObliczNaleznosciZProgiem(PODATEK_2022, ABrutto, ABruttoRok, False);
end;

class function TPodatek.ObliczTylkoPodatek1ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg1Procent, False, False);
end;

class function TPodatek.ObliczTylkoPodatek2ProgMiesiac(ABrutto: currency): currency;
begin
  Result := ObliczNaleznosciStalaStawka(
    PODATEK_2022, ABrutto, PODATEK_2022.PodatekProg2Procent, False, False);
end;

end.
