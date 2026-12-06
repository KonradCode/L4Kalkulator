unit OknoGlowne;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls,
  Spin, Grids;

type

  { TForm1 }

  TForm1 = class(TForm)
    ButtonL4Kalendarz: TButton;
    ButtonOblicz: TButton;
    ButtonWyczysc: TButton;
    ButtonZakresKalendarz: TButton;
    ButtonZakresOblicz: TButton;
    ButtonZakresWyczysc: TButton;
    ComboBoxDodatekMotyw: TComboBox;
    ComboBoxZakresDodatek: TComboBox;
    ComboBoxZakresMiesDo: TComboBox;
    ComboBoxZakresMiesOd: TComboBox;
    EditDodatekNetto1: TEdit;
    EditDodatekNetto2: TEdit;
    EditDodatekPotraceniaBrutto: TEdit;
    EditL4Dni: TEdit;
    EditPensjaBrutto: TEdit;
    EditPensjaNetto1: TEdit;
    EditPensjaNetto2: TEdit;
    EditPensjaPotraceniaBrutto: TEdit;
    EditRazemNetto1: TEdit;
    EditRazemNetto2: TEdit;
    EditZakresDniL4: TEdit;
    EditZakresDodatekNetto1: TEdit;
    EditZakresDodatekNetto2: TEdit;
    EditZakresL4Dni: TEdit;
    EditZakresMiesiecy: TEdit;
    EditZakresPensjaBrutto: TEdit;
    EditZakresPensjaNetto1: TEdit;
    EditZakresPensjaNetto2: TEdit;
    EditZakresPotrDodatekBrutto: TEdit;
    EditZakresPotrPensjaBrutto: TEdit;
    EditZakresRazemNetto1: TEdit;
    EditZakresRazemNetto2: TEdit;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    GroupBox5: TGroupBox;
    GroupBoxZakresDane: TGroupBox;
    GroupBoxZakresMiesiace: TGroupBox;
    GroupBoxZakresNetto: TGroupBox;
    GroupBoxZakresOkres: TGroupBox;
    GroupBoxZakresPotracenia: TGroupBox;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label19: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    LabelRazem1: TLabel;
    LabelRazem2: TLabel;
    LabelRazemNetto: TLabel;
    LabelZakresDniL4: TLabel;
    LabelZakresDo: TLabel;
    LabelZakresDodatek: TLabel;
    LabelZakresDodatek1: TLabel;
    LabelZakresDodatek2: TLabel;
    LabelZakresDodatekNetto: TLabel;
    LabelZakresL4Dni: TLabel;
    LabelZakresMiesiecy: TLabel;
    LabelZakresOd: TLabel;
    LabelZakresPensja: TLabel;
    LabelZakresPensja1: TLabel;
    LabelZakresPensja2: TLabel;
    LabelZakresPensjaNetto: TLabel;
    LabelZakresPotrDodatek: TLabel;
    LabelZakresPotrPensja: TLabel;
    LabelZakresRazem1: TLabel;
    LabelZakresRazem2: TLabel;
    LabelZakresRazemNetto: TLabel;
    PageControl1: TPageControl;
    ScrollBox1: TScrollBox;
    ScrollBoxZakres: TScrollBox;
    SpinEditZakresRokDo: TSpinEdit;
    SpinEditZakresRokOd: TSpinEdit;
    StatusBar1: TStatusBar;
    StringGridZakres: TStringGrid;
    TabJedenMiesiac: TTabSheet;
    TabZakres: TTabSheet;

    procedure ButtonL4KalendarzClick(Sender: TObject);
    procedure ButtonObliczClick(Sender: TObject);
    procedure ButtonWyczyscClick(Sender: TObject);
    procedure ButtonZakresKalendarzClick(Sender: TObject);
    procedure ButtonZakresObliczClick(Sender: TObject);
    procedure ButtonZakresWyczyscClick(Sender: TObject);
    procedure EditL4DniExit(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure PustyStringNaZero(Sender: TObject);
    procedure StatusBar1DblClick(Sender: TObject);
    procedure WyczyscWszystkiePola;
  private
  const
    URL = 'https://github.com/KonradCode/L4Kalkulator/releases';
    MAKS_MIESIECY_ZAKRESU = 120;

    procedure DopasujUkladDoDPI;
    procedure DopasujRozmiarOknaDoEkranu;
    procedure DopasujKolumnyTabeliZakresu;
    procedure InicjalizujTabeleZakresu;
    procedure WyczyscTabeleZakresu;
    procedure UstawDomyslnyZakresMiesiecy;
    procedure UstawZakresMiesiecyZDat(ADataOd, ADataDo: TDateTime);
    procedure WyczyscPolaKontenera(AKontener: TWinControl);
    procedure AktualizujDomyslnyPrzycisk;
    procedure ObliczWyplate;
    procedure ObliczWyplateZakres;

  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}
uses DateUtils, L4, oknozakresdni, podatek, LCLIntf, wersja;

{ TForm1 }

procedure TForm1.PustyStringNaZero(Sender: TObject);
begin
  if (Sender is TEdit) then
  begin
    if Trim(TEdit(Sender).Text) = '' then
      TEdit(Sender).Text := '0';
  end
  else if (Sender is TComboBox) then
  begin
    if Trim(TComboBox(Sender).Text) = '' then
      TComboBox(Sender).Text := '0';
  end;
end;

procedure TForm1.StatusBar1DblClick(Sender: TObject);
begin
  OpenURL(URL);
end;

procedure TForm1.WyczyscPolaKontenera(AKontener: TWinControl);
var
  i: integer;
  ctrl: TControl;
begin
  for i := 0 to AKontener.ControlCount - 1 do
  begin
    ctrl := AKontener.Controls[i];
    if ctrl is TEdit then
      TEdit(ctrl).Text := '0'
    else if (ctrl is TComboBox) and (TComboBox(ctrl).Style <> csDropDownList) then
    begin
      TComboBox(ctrl).ItemIndex := 0;
      TComboBox(ctrl).Text := '0';
    end
    else if ctrl is TWinControl then
      WyczyscPolaKontenera(TWinControl(ctrl));
  end;
end;

procedure TForm1.WyczyscWszystkiePola;
begin
  WyczyscPolaKontenera(ScrollBox1);
end;

procedure TForm1.UstawDomyslnyZakresMiesiecy;
var
  rok, mies, dzien: Word;
begin
  DecodeDate(Date, rok, mies, dzien);
  ComboBoxZakresMiesOd.ItemIndex := mies - 1;
  SpinEditZakresRokOd.Value := rok;
  ComboBoxZakresMiesDo.ItemIndex := mies - 1;
  SpinEditZakresRokDo.Value := rok;
end;

procedure TForm1.UstawZakresMiesiecyZDat(ADataOd, ADataDo: TDateTime);
var
  rokOd, miesOd, dzienOd, rokDo, miesDo, dzienDo: Word;
begin
  DecodeDate(ADataOd, rokOd, miesOd, dzienOd);
  DecodeDate(ADataDo, rokDo, miesDo, dzienDo);
  ComboBoxZakresMiesOd.ItemIndex := miesOd - 1;
  SpinEditZakresRokOd.Value := rokOd;
  ComboBoxZakresMiesDo.ItemIndex := miesDo - 1;
  SpinEditZakresRokDo.Value := rokDo;
end;

procedure TForm1.InicjalizujTabeleZakresu;
begin
  StringGridZakres.ColCount := 6;
  StringGridZakres.FixedCols := 0;
  StringGridZakres.FixedRows := 1;
  StringGridZakres.RowCount := 1;
  StringGridZakres.Cells[0, 0] := 'Miesiąc';
  StringGridZakres.Cells[1, 0] := 'Dni L4';
  StringGridZakres.Cells[2, 0] := 'Potr. pensji';
  StringGridZakres.Cells[3, 0] := 'Potr. dodatku';
  StringGridZakres.Cells[4, 0] := 'Netto I próg';
  StringGridZakres.Cells[5, 0] := 'Netto II próg';
  DopasujKolumnyTabeliZakresu;
end;

procedure TForm1.WyczyscTabeleZakresu;
begin
  StringGridZakres.RowCount := 1;
end;

procedure TForm1.DopasujKolumnyTabeliZakresu;
var
  DostepnaSzer, SzerMies, SzerDni, SzerKwota, i: integer;
begin
  if StringGridZakres.ColCount < 6 then
    Exit;

  DostepnaSzer := StringGridZakres.ClientWidth;
  if DostepnaSzer <= 0 then
    Exit;

  SzerMies := ScaleDesignToForm(86);
  SzerDni := ScaleDesignToForm(62);
  SzerKwota := (DostepnaSzer - SzerMies - SzerDni) div 4;
  if SzerKwota < ScaleDesignToForm(85) then
    SzerKwota := ScaleDesignToForm(85);

  StringGridZakres.ColWidths[0] := SzerMies;
  StringGridZakres.ColWidths[1] := SzerDni;
  for i := 2 to 4 do
    StringGridZakres.ColWidths[i] := SzerKwota;
  StringGridZakres.ColWidths[5] := DostepnaSzer - SzerMies - SzerDni - 3 * SzerKwota;
  if StringGridZakres.ColWidths[5] < SzerKwota then
    StringGridZakres.ColWidths[5] := SzerKwota;
end;

procedure TForm1.AktualizujDomyslnyPrzycisk;
begin
  if PageControl1.ActivePage = TabZakres then
  begin
    ButtonOblicz.Default := False;
    ButtonZakresOblicz.Default := True;
  end
  else
  begin
    ButtonZakresOblicz.Default := False;
    ButtonOblicz.Default := True;
  end;
end;

procedure TForm1.DopasujUkladDoDPI;
var
  Odstep, WysPaska, PozostalaWys: integer;
begin
  Odstep := ScaleDesignToForm(6);
  GroupBox1.Height := ButtonOblicz.Top + ButtonOblicz.Height +
    (GroupBox1.Height - GroupBox1.ClientHeight) + ScaleDesignToForm(8);
  GroupBox5.Height := EditDodatekPotraceniaBrutto.Top + EditDodatekPotraceniaBrutto.Height +
    (GroupBox5.Height - GroupBox5.ClientHeight) + Odstep;
  GroupBox2.Height := EditRazemNetto1.Top + EditRazemNetto1.Height +
    (GroupBox2.Height - GroupBox2.ClientHeight) + Odstep;

  GroupBoxZakresOkres.Height := ComboBoxZakresMiesOd.Top + ComboBoxZakresMiesOd.Height +
    (GroupBoxZakresOkres.Height - GroupBoxZakresOkres.ClientHeight) + Odstep;
  GroupBoxZakresDane.Height := ButtonZakresOblicz.Top + ButtonZakresOblicz.Height +
    (GroupBoxZakresDane.Height - GroupBoxZakresDane.ClientHeight) + ScaleDesignToForm(8);
  GroupBoxZakresPotracenia.Height := EditZakresPotrDodatekBrutto.Top + EditZakresPotrDodatekBrutto.Height +
    (GroupBoxZakresPotracenia.Height - GroupBoxZakresPotracenia.ClientHeight) + Odstep;
  GroupBoxZakresNetto.Height := EditZakresRazemNetto1.Top + EditZakresRazemNetto1.Height +
    (GroupBoxZakresNetto.Height - GroupBoxZakresNetto.ClientHeight) + Odstep;

  PozostalaWys := ScrollBoxZakres.ClientHeight -
    (GroupBoxZakresOkres.Height + GroupBoxZakresDane.Height +
     GroupBoxZakresPotracenia.Height + GroupBoxZakresNetto.Height);
  if PozostalaWys > ScaleDesignToForm(170) then
    GroupBoxZakresMiesiace.Height := PozostalaWys
  else
    GroupBoxZakresMiesiace.Height := ScaleDesignToForm(170);

  StatusBar1.Canvas.Font.Assign(StatusBar1.Font);
  WysPaska := StatusBar1.Canvas.TextHeight('Ag') + ScaleDesignToForm(10);
  if WysPaska < ScaleDesignToForm(29) then
    WysPaska := ScaleDesignToForm(29);
  StatusBar1.Height := WysPaska;
  if StatusBar1.Panels.Count >= 1 then
    StatusBar1.Panels[0].Width := StatusBar1.ClientWidth;

  DopasujKolumnyTabeliZakresu;
end;

procedure TForm1.DopasujRozmiarOknaDoEkranu;
var
  MaxSzer, MaxWys: integer;
begin
  MaxSzer := Screen.WorkAreaWidth - 16;
  MaxWys := Screen.WorkAreaHeight - 16;
  if (MaxSzer > 320) and (Width > MaxSzer) then
    Width := MaxSzer;
  if (MaxWys > 240) and (Height > MaxWys) then
    Height := MaxWys;
  if Left + Width > Screen.WorkAreaLeft + Screen.WorkAreaWidth then
    Left := Screen.WorkAreaLeft + Screen.WorkAreaWidth - Width;
  if Top + Height > Screen.WorkAreaTop + Screen.WorkAreaHeight then
    Top := Screen.WorkAreaTop + Screen.WorkAreaHeight - Height;
end;

procedure TForm1.ObliczWyplate;
var
  pensjaBrutto, dodatekBrutto: currency;
  l4dni: integer;
  bledy: string;
  wynik: TL4MiesiacWynik;
begin
  bledy := '';

  if (not TryStrToCurrPL(EditPensjaBrutto.Text, pensjaBrutto)) or (pensjaBrutto < 0) then
    bledy := bledy + 'Wartość w polu "Pensja brutto" musi być liczbą >= 0.' + LineEnding;

  if (not TryStrToCurrPL(ComboBoxDodatekMotyw.Text, dodatekBrutto)) or (dodatekBrutto < 0) then
    bledy := bledy + 'Wartość w polu "Dodatek motywacyjny" musi być liczbą >= 0.' + LineEnding;

  if (not TryStrToInt(Trim(EditL4Dni.Text), l4dni)) or (l4dni < 0) or (l4dni > 31) then
    bledy := bledy + 'Ilość dni L4 musi być liczbą całkowitą z zakresu 0–31.' + LineEnding;

  if bledy <> '' then
  begin
    ShowMessage('Wystąpiły następujące błędy:' + LineEnding + bledy);
    Exit;
  end;

  wynik := TL4R.ObliczMiesiac(pensjaBrutto, dodatekBrutto, l4dni);

  EditPensjaPotraceniaBrutto.Text := FormatFloat('0.00', wynik.PensjaPotracenieBrutto);
  EditDodatekPotraceniaBrutto.Text := FormatFloat('0.00', wynik.DodatekPotracenieBrutto);

  EditPensjaNetto1.Text := FormatFloat('0.00', wynik.PensjaNetto1Prog);
  EditPensjaNetto2.Text := FormatFloat('0.00', wynik.PensjaNetto2Prog);

  EditDodatekNetto1.Text := FormatFloat('0.00', wynik.DodatekNetto1Prog);
  EditDodatekNetto2.Text := FormatFloat('0.00', wynik.DodatekNetto2Prog);

  EditRazemNetto1.Text := FormatFloat('0.00', wynik.RazemNetto1Prog);
  EditRazemNetto2.Text := FormatFloat('0.00', wynik.RazemNetto2Prog);
end;

procedure TForm1.ObliczWyplateZakres;
var
  pensjaBrutto, dodatekBrutto: currency;
  rokOd, miesOd, rokDo, miesDo, dniL4, maksDni, liczbaMiesiecy, i: integer;
  bledy: string;
  zakres: TL4ZakresWynik;
begin
  bledy := '';

  if (not TryStrToCurrPL(EditZakresPensjaBrutto.Text, pensjaBrutto)) or (pensjaBrutto < 0) then
    bledy := bledy + 'Wartość w polu "Pensja brutto" musi być liczbą >= 0.' + LineEnding;

  if (not TryStrToCurrPL(ComboBoxZakresDodatek.Text, dodatekBrutto)) or (dodatekBrutto < 0) then
    bledy := bledy + 'Wartość w polu "Dodatek motywacyjny" musi być liczbą >= 0.' + LineEnding;

  if (not TryStrToInt(Trim(EditZakresL4Dni.Text), dniL4)) or (dniL4 < 0) then
    bledy := bledy + 'Ilość dni L4 musi być liczbą całkowitą >= 0.' + LineEnding;

  miesOd := ComboBoxZakresMiesOd.ItemIndex + 1;
  rokOd := SpinEditZakresRokOd.Value;
  miesDo := ComboBoxZakresMiesDo.ItemIndex + 1;
  rokDo := SpinEditZakresRokDo.Value;

  if (miesOd < 1) or (miesOd > 12) or (miesDo < 1) or (miesDo > 12) then
    bledy := bledy + 'Wybierz poprawny miesiąc początkowy i końcowy.' + LineEnding
  else if (rokOd > rokDo) or ((rokOd = rokDo) and (miesOd > miesDo)) then
    bledy := bledy + 'Miesiąc początkowy nie może być późniejszy niż końcowy.' + LineEnding
  else
  begin
    liczbaMiesiecy := (rokDo - rokOd) * 12 + (miesDo - miesOd) + 1;
    if liczbaMiesiecy > MAKS_MIESIECY_ZAKRESU then
      bledy := bledy + Format('Maksymalny obsługiwany zakres to %d miesięcy.',
        [MAKS_MIESIECY_ZAKRESU]) + LineEnding
    else if dniL4 >= 0 then
    begin
      maksDni := TL4R.SumaDniKalendarzowychMiesiecy(rokOd, miesOd, rokDo, miesDo);
      if dniL4 > maksDni then
        bledy := bledy + Format(
          'Ilość dni L4 (%d) przekracza liczbę dni w wybranym zakresie miesięcy (%d).',
          [dniL4, maksDni]) + LineEnding;
    end;
  end;

  if bledy <> '' then
  begin
    ShowMessage('Wystąpiły następujące błędy:' + LineEnding + bledy);
    Exit;
  end;

  zakres := TL4R.ObliczZakresMiesiecy(pensjaBrutto, dodatekBrutto,
    rokOd, miesOd, rokDo, miesDo, dniL4);

  EditZakresMiesiecy.Text := IntToStr(zakres.LiczbaMiesiecy);
  EditZakresDniL4.Text := IntToStr(zakres.LacznieDniL4);
  EditZakresPotrPensjaBrutto.Text := FormatFloat('0.00', zakres.SumaPotraceniePensjiBrutto);
  EditZakresPotrDodatekBrutto.Text := FormatFloat('0.00', zakres.SumaPotracenieDodatkuBrutto);

  EditZakresPensjaNetto1.Text := FormatFloat('0.00', zakres.SumaPensjaNetto1Prog);
  EditZakresPensjaNetto2.Text := FormatFloat('0.00', zakres.SumaPensjaNetto2Prog);
  EditZakresDodatekNetto1.Text := FormatFloat('0.00', zakres.SumaDodatekNetto1Prog);
  EditZakresDodatekNetto2.Text := FormatFloat('0.00', zakres.SumaDodatekNetto2Prog);
  EditZakresRazemNetto1.Text := FormatFloat('0.00', zakres.SumaRazemNetto1Prog);
  EditZakresRazemNetto2.Text := FormatFloat('0.00', zakres.SumaRazemNetto2Prog);

  StringGridZakres.RowCount := 1 + Length(zakres.Miesiace);
  for i := 0 to High(zakres.Miesiace) do
  begin
    StringGridZakres.Cells[0, i + 1] :=
      Format('%.4d-%.2d', [zakres.Miesiace[i].Rok, zakres.Miesiace[i].Miesiac]);
    StringGridZakres.Cells[1, i + 1] := IntToStr(zakres.Miesiace[i].DniL4);
    StringGridZakres.Cells[2, i + 1] :=
      FormatFloat('0.00', zakres.Miesiace[i].PensjaPotracenieBrutto);
    StringGridZakres.Cells[3, i + 1] :=
      FormatFloat('0.00', zakres.Miesiace[i].DodatekPotracenieBrutto);
    StringGridZakres.Cells[4, i + 1] :=
      FormatFloat('0.00', zakres.Miesiace[i].RazemNetto1Prog);
    StringGridZakres.Cells[5, i + 1] :=
      FormatFloat('0.00', zakres.Miesiace[i].RazemNetto2Prog);
  end;
  DopasujKolumnyTabeliZakresu;
end;

procedure TForm1.ButtonL4KalendarzClick(Sender: TObject);
var
  Dlg: TFormZakresDni;
begin
  Dlg := TFormZakresDni.Create(Self);
  try
    Dlg.UstawWidocznoscOpcjiMiesiecy(False);
    Dlg.DataOd := Date;
    Dlg.DataDo := Date;
    if Dlg.ShowModal = mrOk then
    begin
      if Dlg.LiczbaDni <= 31 then
        EditL4Dni.Text := IntToStr(Dlg.LiczbaDni)
      else if MessageDlg('Zakres przekracza 31 dni',
        Format('Wybrany okres obejmuje %d dni L4. Czy przenieść te dane na zakładkę "Zakres miesięcy"?',
          [Dlg.LiczbaDni]),
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        EditZakresPensjaBrutto.Text := EditPensjaBrutto.Text;
        ComboBoxZakresDodatek.Text := ComboBoxDodatekMotyw.Text;
        EditZakresL4Dni.Text := IntToStr(Dlg.LiczbaDni);
        UstawZakresMiesiecyZDat(Dlg.DataOd, Dlg.DataDo);
        PageControl1.ActivePage := TabZakres;
        AktualizujDomyslnyPrzycisk;
      end;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TForm1.ButtonZakresKalendarzClick(Sender: TObject);
var
  Dlg: TFormZakresDni;
  rokOd, miesOd, rokDo, miesDo: integer;
begin
  Dlg := TFormZakresDni.Create(Self);
  try
    Dlg.UstawWidocznoscOpcjiMiesiecy(True);
    Dlg.UstawMiesiace := True;
    miesOd := ComboBoxZakresMiesOd.ItemIndex + 1;
    rokOd := SpinEditZakresRokOd.Value;
    miesDo := ComboBoxZakresMiesDo.ItemIndex + 1;
    rokDo := SpinEditZakresRokDo.Value;
    if (miesOd >= 1) and (miesOd <= 12) and (miesDo >= 1) and (miesDo <= 12) then
    begin
      Dlg.DataOd := EncodeDate(rokOd, miesOd, 1);
      if (rokDo > rokOd) or ((rokDo = rokOd) and (miesDo >= miesOd)) then
        Dlg.DataDo := EncodeDate(rokDo, miesDo, DaysInAMonth(rokDo, miesDo))
      else
        Dlg.DataDo := EncodeDate(rokOd, miesOd, DaysInAMonth(rokOd, miesOd));
    end;

    if Dlg.ShowModal = mrOk then
    begin
      EditZakresL4Dni.Text := IntToStr(Dlg.LiczbaDni);
      if Dlg.UstawMiesiace then
        UstawZakresMiesiecyZDat(Dlg.DataOd, Dlg.DataDo);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TForm1.ButtonObliczClick(Sender: TObject);
begin
  ObliczWyplate;
end;

procedure TForm1.ButtonWyczyscClick(Sender: TObject);
begin
  WyczyscWszystkiePola;
end;

procedure TForm1.ButtonZakresObliczClick(Sender: TObject);
begin
  ObliczWyplateZakres;
end;

procedure TForm1.ButtonZakresWyczyscClick(Sender: TObject);
begin
  WyczyscPolaKontenera(ScrollBoxZakres);
  UstawDomyslnyZakresMiesiecy;
  WyczyscTabeleZakresu;
end;

procedure TForm1.EditL4DniExit(Sender: TObject);
begin
  PustyStringNaZero(Sender);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  StatusBar1.Panels[0].Text := 'Wersja programu: ' + TAppVersion.GetVersion + ' (' +
    {$IFDEF CPU64}'64-bit'{$ELSE}'32-bit'{$ENDIF} + ')';
  PageControl1.ActivePage := TabJedenMiesiac;
  UstawDomyslnyZakresMiesiecy;
  InicjalizujTabeleZakresu;
  AktualizujDomyslnyPrzycisk;
  DopasujUkladDoDPI;
  DopasujRozmiarOknaDoEkranu;
end;

procedure TForm1.FormResize(Sender: TObject);
begin
  DopasujUkladDoDPI;
end;

procedure TForm1.PageControl1Change(Sender: TObject);
begin
  AktualizujDomyslnyPrzycisk;
end;

end.
