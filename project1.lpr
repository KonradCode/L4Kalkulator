program L4Symulator;

{$mode objfpc}{$H+}

uses
 {$IFDEF UNIX}
  cthreads,
   {$ENDIF} {$IFDEF HASAMIGA}
  athreads,
   {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms,
  OknoGlowne,
  oknozakresdni,
  podatek,
  L4, wersja;

{$R *.res}

begin

  RequireDerivedFormResource := True;
  Application.Scaled:=True;
  Application.Title:='L4Kalkulator';
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
