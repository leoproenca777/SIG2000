unit uClienteRepository;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uCliente;

type
  TClienteRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);
    function BuscarPorCodigoPortal(ACodigoPortal: Integer): TCliente;
  end;

implementation

constructor TClienteRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

function TClienteRepository.BuscarPorCodigoPortal(
  ACodigoPortal: Integer): TCliente;
var
  Query: TFDQuery;
begin
  Result := nil;

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text :=
      'SELECT ID, COD_PORTAL, NOME ' +
      'FROM CLIENTE ' +
      'WHERE COD_PORTAL = :COD_PORTAL';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.Open;

    if not Query.IsEmpty then
    begin
      Result := TCliente.Create(
        Query.FieldByName('ID').AsInteger,
        Query.FieldByName('COD_PORTAL').AsInteger,
        Query.FieldByName('NOME').AsString
      );
    end;
  finally
    Query.Free;
  end;
end;

end.
