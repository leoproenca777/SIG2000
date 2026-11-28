unit uAPIAuth;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Net.HttpClient,
  System.Net.URLClient,
  System.NetConsts,
  Vcl.Dialogs;

type
  TAPIAuth = class
  private
    FAccessToken: string;
    FRefreshToken: string;
  public
    function Login: Boolean;
    function RefreshToken: Boolean;

    property AccessToken: string read FAccessToken;
    property TokenRefresh: string read FRefreshToken;
  end;

implementation

function TAPIAuth.Login: Boolean;
var
  HTTP: THTTPClient;
  Response: IHTTPResponse;
  Body: TStringStream;
  JSON: TJSONObject;
begin
  Result := False;

  HTTP := THTTPClient.Create;
  Body := TStringStream.Create(
    '{"username":"emilys","password":"emilyspass"}',
    TEncoding.UTF8
  );

  try
    HTTP.ContentType := 'application/json';

    try
      Response := HTTP.Post(
        'https://dummyjson.com/auth/login',
        Body
      );
    except
      on E: Exception do
      begin
        ShowMessage(
          'Erro ao conectar na API (Login):' + sLineBreak +
          sLineBreak +
          E.ClassName + ': ' + E.Message
        );
        Exit;
      end;
    end;

    if Response.StatusCode <> 200 then
    begin
      ShowMessage(
        'Falha no Login.' + sLineBreak +
        'HTTP Status: ' + Response.StatusCode.ToString + sLineBreak +
        Response.ContentAsString
      );
      Exit;
    end;

    JSON := TJSONObject.ParseJSONValue(
      Response.ContentAsString
    ) as TJSONObject;

    try
      if JSON = nil then
        Exit;

      FAccessToken := JSON.GetValue<string>('accessToken');
      FRefreshToken := JSON.GetValue<string>('refreshToken');

      Result := (FAccessToken <> '') and (FRefreshToken <> '');
    finally
      JSON.Free;
    end;

  finally
    Body.Free;
    HTTP.Free;
  end;
end;

function TAPIAuth.RefreshToken: Boolean;
var
  HTTP: THTTPClient;
  Response: IHTTPResponse;
  Body: TStringStream;
  JSON: TJSONObject;
  NovoRefreshToken: string;
begin
  Result := False;

  if FRefreshToken = '' then
    Exit;

  HTTP := THTTPClient.Create;
  Body := TStringStream.Create(
    '{"refreshToken":"' + FRefreshToken +
    '","expiresInMins":30}',
    TEncoding.UTF8
  );

  try
    HTTP.ContentType := 'application/json';

    try
      Response := HTTP.Post(
        'https://dummyjson.com/auth/refresh',
        Body
      );
    except
      on E: Exception do
      begin
        ShowMessage(
          'Erro ao conectar na API (Refresh Token):' + sLineBreak +
          sLineBreak +
          E.ClassName + ': ' + E.Message
        );
        Exit;
      end;
    end;

    if Response.StatusCode <> 200 then
    begin
      ShowMessage(
        'Falha ao renovar Token.' + sLineBreak +
        'HTTP Status: ' + Response.StatusCode.ToString + sLineBreak +
        Response.ContentAsString
      );
      Exit;
    end;

    JSON := TJSONObject.ParseJSONValue(
      Response.ContentAsString
    ) as TJSONObject;

    try
      if JSON = nil then
        Exit;

      FAccessToken := JSON.GetValue<string>('accessToken');

      NovoRefreshToken := JSON.GetValue<string>(
        'refreshToken',
        ''
      );

      if NovoRefreshToken <> '' then
        FRefreshToken := NovoRefreshToken;

      Result := FAccessToken <> '';
    finally
      JSON.Free;
    end;

  finally
    Body.Free;
    HTTP.Free;
  end;
end;

end.
