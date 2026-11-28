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
  public
    constructor Create(AAuth: TAPIAuth);
    function BuscarCarrinho(ACartID: Integer): TJSONObject;
  end;

implementation

constructor TAPICart.Create(AAuth: TAPIAuth);
begin
  inherited Create;
  FAuth := AAuth;
end;

function TAPICart.BuscarCarrinho(ACartID: Integer): TJSONObject;
var
  HTTP: THTTPClient;
  Response: IHTTPResponse;
  URL: string;
begin
  Result := nil;

  URL := Format(
    'https://dummyjson.com/auth/carts/%d',
    [ACartID]
  );

  HTTP := THTTPClient.Create;
  try
    HTTP.CustomHeaders['Authorization'] :=
      'Bearer ' + FAuth.AccessToken;

    Response := HTTP.Get(URL);

    if Response.StatusCode = 401 then
    begin
      if not FAuth.RefreshToken then
        Exit;

      HTTP.CustomHeaders['Authorization'] :=
        'Bearer ' + FAuth.AccessToken;

      Response := HTTP.Get(URL);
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
