program testrunner;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, consoletestrunner, TestL4, TestPodatek;

type
  { TAppTestRunner }
  TAppTestRunner = class(TTestRunner)
  end;

var
  Application: TAppTestRunner;

begin
  Application := TAppTestRunner.Create(nil);
  try
    Application.Title := 'L4Kalkulator FPCUnit Test Runner';
    Application.Initialize;
    Application.Run;
  finally
    Application.Free;
  end;
end.
