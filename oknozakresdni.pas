unit oknozakresdni;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Calendar;

type

  { TFormZakresDni }

  TFormZakresDni = class(TForm)
    ButtonAnuluj: TButton;
    ButtonZastosuj: TButton;
    CalendarDo: TCalendar;
    CalendarOd: TCalendar;
    CheckBoxUstawMiesiace: TCheckBox;
    GroupBoxDo: TGroupBox;
    GroupBoxOd: TGroupBox;
    LabelPodsumowanie: TLabel;
    procedure CalendarChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FLiczbaDni: integer;
    function GetDataDo: TDateTime;
    function GetDataOd: TDateTime;
    function GetUstawMiesiace: Boolean;
    procedure SetDataDo(AValue: TDateTime);
    procedure SetDataOd(AValue: TDateTime);
    procedure SetUstawMiesiace(AValue: Boolean);
    procedure AktualizujPodsumowanie;
  public
    procedure UstawWidocznoscOpcjiMiesiecy(AWidoczne: Boolean);
    property DataOd: TDateTime read GetDataOd write SetDataOd;
    property DataDo: TDateTime read GetDataDo write SetDataDo;
    property LiczbaDni: integer read FLiczbaDni;
    property UstawMiesiace: Boolean read GetUstawMiesiace write SetUstawMiesiace;
  end;

implementation

{$R *.lfm}

uses
  DateUtils, L4;

{ TFormZakresDni }

procedure TFormZakresDni.FormCreate(Sender: TObject);
begin
  CalendarOd.DateTime := Date;
  CalendarDo.DateTime := Date;
  AktualizujPodsumowanie;
end;

procedure TFormZakresDni.CalendarChange(Sender: TObject);
begin
  AktualizujPodsumowanie;
end;

function TFormZakresDni.GetDataOd: TDateTime;
begin
  Result := DateOf(CalendarOd.DateTime);
end;

function TFormZakresDni.GetDataDo: TDateTime;
begin
  Result := DateOf(CalendarDo.DateTime);
end;

procedure TFormZakresDni.SetDataOd(AValue: TDateTime);
begin
  CalendarOd.DateTime := DateOf(AValue);
  AktualizujPodsumowanie;
end;

procedure TFormZakresDni.SetDataDo(AValue: TDateTime);
begin
  CalendarDo.DateTime := DateOf(AValue);
  AktualizujPodsumowanie;
end;

function TFormZakresDni.GetUstawMiesiace: Boolean;
begin
  Result := CheckBoxUstawMiesiace.Checked;
end;

procedure TFormZakresDni.SetUstawMiesiace(AValue: Boolean);
begin
  CheckBoxUstawMiesiace.Checked := AValue;
end;

procedure TFormZakresDni.UstawWidocznoscOpcjiMiesiecy(AWidoczne: Boolean);
begin
  CheckBoxUstawMiesiace.Visible := AWidoczne;
end;

procedure TFormZakresDni.AktualizujPodsumowanie;
var
  dataOdWybrana, dataDoWybrana: TDateTime;
begin
  dataOdWybrana := DateOf(CalendarOd.DateTime);
  dataDoWybrana := DateOf(CalendarDo.DateTime);

  if dataOdWybrana > dataDoWybrana then
  begin
    FLiczbaDni := 0;
    LabelPodsumowanie.Font.Color := clRed;
    LabelPodsumowanie.Caption :=
      'Data początkowa nie może być późniejsza niż data końcowa.';
    ButtonZastosuj.Enabled := False;
  end
  else
  begin
    FLiczbaDni := TL4R.PoliczDniKalendarzoweZakresu(dataOdWybrana, dataDoWybrana);
    LabelPodsumowanie.Font.Color := clDefault;
    LabelPodsumowanie.Caption := Format('Wybrany okres: %s – %s   |   Liczba dni L4: %d',
      [FormatDateTime('yyyy-mm-dd', dataOdWybrana),
       FormatDateTime('yyyy-mm-dd', dataDoWybrana),
       FLiczbaDni]);
    ButtonZastosuj.Enabled := True;
  end;
end;

end.
