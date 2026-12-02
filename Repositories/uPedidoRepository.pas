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

    function ConsultarPedidos(const APedido, ACliente: string): TFDQuery;
    function ConsultarItensPedido(APedidoID: Integer): TFDQuery;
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

function TPedidoRepository.ConsultarPedidos(
  const APedido, ACliente: string): TFDQuery;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);

  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ' +
      '  P.ID, ' +
      '  P.COD_PORTAL, ' +
      '  C.NOME AS CLIENTE, ' +
      '  P.DATA_IMPORTACAO, ' +
      '  P.TOTAL_LIQUIDO ' +
      'FROM PEDIDO P ' +
      'INNER JOIN CLIENTE C ON C.ID = P.CLIENTE_ID ' +
      'WHERE (:PEDIDO_VAZIO = 1 ' +
      '   OR CAST(P.COD_PORTAL AS VARCHAR(20)) CONTAINING :FILTRO_PEDIDO) ' +
      'AND (:CLIENTE_VAZIO = 1 ' +
      '   OR C.NOME CONTAINING :FILTRO_CLIENTE) ' +
      'ORDER BY P.ID ASC';

    Query.ParamByName('PEDIDO_VAZIO').AsInteger :=
      Ord(APedido.Trim = '');

    Query.ParamByName('CLIENTE_VAZIO').AsInteger :=
      Ord(ACliente.Trim = '');

    Query.ParamByName('FILTRO_PEDIDO').DataType := ftString;
    Query.ParamByName('FILTRO_PEDIDO').Size := 20;
    Query.ParamByName('FILTRO_PEDIDO').AsString := APedido.Trim;

    Query.ParamByName('FILTRO_CLIENTE').DataType := ftString;
    Query.ParamByName('FILTRO_CLIENTE').Size := 100;
    Query.ParamByName('FILTRO_CLIENTE').AsString := ACliente.Trim;

    Query.Open;

    Result := Query;
  except
    Query.Free;
    raise;
  end;
end;

function TPedidoRepository.ConsultarItensPedido(
  APedidoID: Integer): TFDQuery;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);

  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ' +
      '  PI.SEQUENCIA, ' +
      '  P.COD_PORTAL AS COD_PRODUTO, ' +
      '  P.DESCRICAO, ' +
      '  PI.QUANTIDADE, ' +
      '  PI.PRECO_UNITARIO, ' +
      '  PI.TOTAL_LIQUIDO ' +
      'FROM PEDIDO_ITEM PI ' +
      'INNER JOIN PRODUTO P ON P.ID = PI.PRODUTO_ID ' +
      'WHERE PI.PEDIDO_ID = :PEDIDO_ID ' +
      'ORDER BY PI.SEQUENCIA';

    Query.ParamByName('PEDIDO_ID').AsInteger := APedidoID;
    Query.Open;

    Result := Query;
  except
    Query.Free;
    raise;
  end;
end;

end.
