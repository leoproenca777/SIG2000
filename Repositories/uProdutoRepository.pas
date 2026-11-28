unit uProdutoRepository;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProduto;

type
  TProdutoRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);

    function BuscarPorCodigoPortal(ACodigoPortal: Integer): TProduto;
  end;

implementation

constructor TProdutoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

function TProdutoRepository.BuscarPorCodigoPortal(ACodigoPortal: Integer): TProduto;
var
  Query: TFDQuery;
begin
  Result := nil;

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID, COD_PORTAL, DESCRICAO ' +
      'FROM PRODUTO ' +
      'WHERE COD_PORTAL = :COD_PORTAL';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.Open;

    if not Query.IsEmpty then
      Result := TProduto.Create(
        Query.FieldByName('ID').AsInteger,
        Query.FieldByName('COD_PORTAL').AsInteger,
        Query.FieldByName('DESCRICAO').AsString
      );

  finally
    Query.Free;
  end;
end;

end.
