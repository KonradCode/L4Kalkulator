unit wersja;

{$mode ObjFPC}{$H+}

interface

type
  { TAppVersion }
  TAppVersion = class
  private
    class var FVersion: string;
    class function RetrieveVersion: string;
  public
    class function GetVersion: string;
  end;

implementation

uses
  Windows, SysUtils;

{ TAppVersion }

class function TAppVersion.RetrieveVersion: string;
var
  ExePath: UnicodeString;
  InfoSize, Wnd: DWORD;
  VerBuf: Pointer;
  VerSize: UINT;
  VerValue: PVSFixedFileInfo;
begin
  Result := '1.0.1';
  ExePath := UnicodeString(ParamStr(0));
  Wnd := 0;
  InfoSize := GetFileVersionInfoSizeW(PWideChar(ExePath), Wnd);
  if InfoSize = 0 then
    Exit;

  GetMem(VerBuf, InfoSize);
  try
    if GetFileVersionInfoW(PWideChar(ExePath), Wnd, InfoSize, VerBuf) then
    begin
      VerValue := nil;
      VerSize := 0;
      if VerQueryValueW(VerBuf, '\', Pointer(VerValue), VerSize) and Assigned(VerValue) then
      begin
        with VerValue^ do
          Result := Format('%d.%d.%d.%d', [HiWord(dwFileVersionMS),
            LoWord(dwFileVersionMS), HiWord(dwFileVersionLS),
            LoWord(dwFileVersionLS)]);
      end;
    end;
  finally
    FreeMem(VerBuf);
  end;
end;

class function TAppVersion.GetVersion: string;
begin
  if FVersion = '' then
    FVersion := RetrieveVersion;
  Result := FVersion;
end;

end.
