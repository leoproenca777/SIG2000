unit uPedidoRepository;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uPedido,
  uPedidoItem;

type
  TPedidoRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);

    function PedidoJaImportado(ACodigoPortal: Integer): Boolean;
    procedure GravarPedido(APedido: TPedido);
  end;

implementation

constructor TPedidoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

function TPedidoRepository.PedidoJaImportado(
  ACodigoPortal: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;
    Query.SQL.Text :=
      'SELECT ID FROM PEDIDO WHERE COD_PORTAL = :COD_PORTAL';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.Open;

    Result := not Query.IsEmpty;
  finally
    Query.Free;
  end;
end;

procedure TPedidoRepository.GravarPedido(APedido: TPedido);
var
  Query: TFDQuery;
  PedidoID: Integer;
  Item: TPedidoItem;
begin
  PedidoID := FConnection.ExecSQLScalar(
    'SELECT GEN_ID(GEN_PEDIDO, 1) FROM RDB$DATABASE'
  );

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'INSERT INTO PEDIDO ' +
      '(ID, COD_PORTAL, CLIENTE_ID, DATA_IMPORTACAO, TOTAL_LIQUIDO) ' +
      'VALUES (:ID, :COD_PORTAL, :CLIENTE_ID, :DATA_IMPORTACAO, :TOTAL_LIQUIDO)';

    Query.ParamByName('ID').AsInteger := PedidoID;
    Query.ParamByName('COD_PORTAL').AsInteger := APedido.CodigoPortal;
    Query.ParamByName('CLIENTE_ID').AsInteger := APedido.ClienteID;
    Query.ParamByName('DATA_IMPORTACAO').AsDateTime := Now;
    Query.ParamByName('TOTAL_LIQUIDO').AsCurrency := APedido.TotalLiquido;

    Query.ExecSQL;

    Query.SQL.Text :=
      'INSERT INTO PEDIDO_ITEM ' +
      '(PEDIDO_ID, SEQUENCIA, PRODUTO_ID, QUANTIDADE, PRECO_UNITARIO, TOTAL_LIQUIDO) ' +
      'VALUES (:PEDIDO_ID, :SEQUENCIA, :PRODUTO_ID, :QUANTIDADE, :PRECO_UNITARIO, :TOTAL_LIQUIDO)';

    for Item in APedido.Itens do
    begin
      Query.ParamByName('PEDIDO_ID').AsInteger := PedidoID;
      Query.ParamByName('SEQUENCIA').AsInteger := Item.Sequencia;
      Query.ParamByName('PRODUTO_ID').AsInteger := Item.ProdutoID;
      Query.ParamByName('QUANTIDADE').AsInteger := Item.Quantidade;
      Query.ParamByName('PRECO_UNITARIO').AsCurrency := Item.PrecoUnitario;
      Query.ParamByName('TOTAL_LIQUIDO').AsCurrency := Item.TotalLiquido;

      Query.ExecSQL;
    end;
  finally
    Query.Free;
  end;
end;

end.
