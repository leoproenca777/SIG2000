unit uAPICart;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Net.HttpClient,
  System.Net.URLClient,
  System.NetConsts,
  uAPIAuth;

type
  TAPICart = class
  private
    FAuth: TAPIAuth;
    FUltimoStatusCode: Integer;
  public
    constructor Create(AAuth: TAPIAuth);

    function BuscarCarrinho(
      ACartID: Integer;
      AStatusHTTPSimulado: Integer = 0
    ): TJSONObject;

    property UltimoStatusCode: Integer
      read FUltimoStatusCode;
  end;

implementation

constructor TAPICart.Create(AAuth: TAPIAuth);
begin
  inherited Create;
  FAuth := AAuth;
  FUltimoStatusCode := 0;
end;

function TAPICart.BuscarCarrinho(
  ACartID: Integer;
  AStatusHTTPSimulado: Integer
): TJSONObject;
var
  HTTP: THTTPClient;
  Response: IHTTPResponse;
  URL: string;
begin
  Result := nil;
  FUltimoStatusCode := 0;

  // Simulação de respostas HTTP para os testes do CA09.
  // Não realiza chamada externa quando a simulação está ativa.
  if AStatusHTTPSimulado <> 0 then
  begin
    if (AStatusHTTPSimulado <> 404) and
       (AStatusHTTPSimulado <> 503) then
      raise Exception.Create(
        'Status HTTP simulado inválido. Utilize 404 ou 503.'
      );

    FUltimoStatusCode := AStatusHTTPSimulado;
    Exit;
  end;

  URL := Format(
    'https://dummyjson.com/auth/carts/%d',
    [ACartID]
  );

  HTTP := THTTPClient.Create;
  try
    HTTP.CustomHeaders['Authorization'] :=
      'Bearer ' + FAuth.AccessToken;

    Response := HTTP.Get(URL);
    FUltimoStatusCode := Response.StatusCode;

    if Response.StatusCode = 401 then
    begin
      if not FAuth.RefreshToken then
        Exit;

      HTTP.CustomHeaders['Authorization'] :=
        'Bearer ' + FAuth.AccessToken;

      Response := HTTP.Get(URL);
      FUltimoStatusCode := Response.StatusCode;
    end;

    if Response.StatusCode <> 200 then
      Exit;

    Result := TJSONObject.ParseJSONValue(
      Response.ContentAsString
    ) as TJSONObject;

  finally
    HTTP.Free;
  end;
end;

end.
