unit OknoGlowne;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ComCtrls;

type

  { TForm1 }

  TForm1 = class(TForm)
    ButtonOblicz: TButton;
    ButtonWyczysc: TButton;
    ComboBoxDodatekMotyw: TComboBox;
    EditDodatekNetto2: TEdit;
    EditPensjaNetto2: TEdit;
    EditPensjaPotraceniaBrutto: TEdit;
    EditPensjaNetto1: TEdit;
    EditDodatekNetto1: TEdit;
    EditRazemNetto1: TEdit;
    EditRazemNetto2: TEdit;
    EditPensjaBrutto: TEdit;
    EditL4Dni: TEdit;
    EditDodatekPotraceniaBrutto: TEdit;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    GroupBox5: TGroupBox;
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
    ScrollBox1: TScrollBox;
    StatusBar1: TStatusBar;

    procedure ButtonObliczClick(Sender: TObject);
    procedure ButtonWyczyscClick(Sender: TObject);
    procedure EditL4DniExit(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure PustyStringNaZero(Sender: TObject);
    procedure StatusBar1DblClick(Sender: TObject);
    procedure WyczyscWszystkiePola;
  private
  const
    URL = 'https://github.com/KonradCode/L4Kalkulator/releases';

    procedure DopasujUkladDoDPI;
    procedure DopasujRozmiarOknaDoEkranu;
    procedure ObliczWyplate;

  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}
uses L4, podatek, LCLIntf, wersja;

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

procedure TForm1.WyczyscWszystkiePola;
var
  i: integer;
begin
  for i := 0 to ComponentCount - 1 do
  begin
    if Components[i] is TEdit then
      TEdit(Components[i]).Text := '0';
  end;
  ComboBoxDodatekMotyw.ItemIndex := 0;
  ComboBoxDodatekMotyw.Text := '0';
end;

procedure TForm1.DopasujUkladDoDPI;
var
  Odstep, WysPaska: integer;
begin
  Odstep := ScaleDesignToForm(6);
  GroupBox1.Height := ButtonOblicz.Top + ButtonOblicz.Height +
    (GroupBox1.Height - GroupBox1.ClientHeight) + ScaleDesignToForm(8);
  GroupBox5.Height := EditDodatekPotraceniaBrutto.Top + EditDodatekPotraceniaBrutto.Height +
    (GroupBox5.Height - GroupBox5.ClientHeight) + Odstep;
  GroupBox2.Height := EditRazemNetto1.Top + EditRazemNetto1.Height +
    (GroupBox2.Height - GroupBox2.ClientHeight) + Odstep;

  StatusBar1.Canvas.Font.Assign(StatusBar1.Font);
  WysPaska := StatusBar1.Canvas.TextHeight('Ag') + ScaleDesignToForm(10);
  if WysPaska < ScaleDesignToForm(29) then
    WysPaska := ScaleDesignToForm(29);
  StatusBar1.Height := WysPaska;
  if StatusBar1.Panels.Count >= 1 then
    StatusBar1.Panels[0].Width := StatusBar1.ClientWidth;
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
  pensjaBrutto, dodatekBrutto, pensjaPotracenia, dodatekPotracenia,
  pensjaPoPotraceniu, dodatekPoPotraceniu,
  pensjaNetto1Prog, pensjaNetto2Prog, dodatekNetto1Prog, dodatekNetto2Prog: currency;
  l4dni: integer;
  bledy: string;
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

  pensjaPotracenia := TL4R.ObliczPotraceniaPensji(pensjaBrutto, l4dni);
  dodatekPotracenia := TL4R.ObliczPotraceniaDodatku(dodatekBrutto, l4dni);

  pensjaPoPotraceniu := pensjaBrutto - pensjaPotracenia;
  if pensjaPoPotraceniu > 0 then
  begin
    pensjaNetto1Prog := pensjaPoPotraceniu - TPodatek.ObliczPodatki1ProgMiesiac(pensjaPoPotraceniu);
    pensjaNetto2Prog := pensjaPoPotraceniu - TPodatek.ObliczPodatki2ProgMiesiac(pensjaPoPotraceniu);
  end
  else
  begin
    pensjaNetto1Prog := 0;
    pensjaNetto2Prog := 0;
  end;

  dodatekPoPotraceniu := dodatekBrutto - dodatekPotracenia;
  if dodatekPoPotraceniu > 0 then
  begin
    dodatekNetto1Prog := dodatekPoPotraceniu - TPodatek.ObliczPodatkiDodatku1ProgMiesiac(dodatekPoPotraceniu);
    dodatekNetto2Prog := dodatekPoPotraceniu - TPodatek.ObliczPodatkiDodatku2ProgMiesiac(dodatekPoPotraceniu);
  end
  else
  begin
    dodatekNetto1Prog := 0;
    dodatekNetto2Prog := 0;
  end;

  EditPensjaPotraceniaBrutto.Text := FormatFloat('0.00', pensjaPotracenia);
  EditDodatekPotraceniaBrutto.Text := FormatFloat('0.00', dodatekPotracenia);

  EditPensjaNetto1.Text := FormatFloat('0.00', pensjaNetto1Prog);
  EditPensjaNetto2.Text := FormatFloat('0.00', pensjaNetto2Prog);

  EditDodatekNetto1.Text := FormatFloat('0.00', dodatekNetto1Prog);
  EditDodatekNetto2.Text := FormatFloat('0.00', dodatekNetto2Prog);

  EditRazemNetto1.Text := FormatFloat('0.00', pensjaNetto1Prog + dodatekNetto1Prog);
  EditRazemNetto2.Text := FormatFloat('0.00', pensjaNetto2Prog + dodatekNetto2Prog);
end;

procedure TForm1.ButtonObliczClick(Sender: TObject);
begin
  ObliczWyplate;
end;

procedure TForm1.ButtonWyczyscClick(Sender: TObject);
begin
  WyczyscWszystkiePola;
end;

procedure TForm1.EditL4DniExit(Sender: TObject);
begin
  PustyStringNaZero(Sender);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  StatusBar1.Panels[0].Text := 'Wersja programu: ' + TAppVersion.GetVersion + ' (' +
    {$IFDEF CPU64}'64-bit'{$ELSE}'32-bit'{$ENDIF} + ')';
  DopasujUkladDoDPI;
  DopasujRozmiarOknaDoEkranu;
end;

procedure TForm1.FormResize(Sender: TObject);
begin
  DopasujUkladDoDPI;
end;

end.
