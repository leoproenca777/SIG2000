unit uImportacaoRepository;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param;

type
  TImportacaoRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);

    function CriarTentativa(
      ACodigoPedidoPortal: Integer;
      ATentativaOrigemID: Integer = 0
    ): Integer;

    procedure FinalizarTentativa(
      AID: Integer;
      const AStatus, AMensagem: string
    );

    function ConsultarHistorico: TFDQuery;
  end;

implementation

constructor TImportacaoRepository.Create(
  AConnection: TFDConnection
);
begin
  inherited Create;
  FConnection := AConnection;
end;

function TImportacaoRepository.CriarTentativa(
  ACodigoPedidoPortal: Integer;
  ATentativaOrigemID: Integer
): Integer;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'INSERT INTO IMPORTACAO_TENTATIVA ' +
      '(ID, COD_PEDIDO_PORTAL, INICIO, STATUS, TENTATIVA_ORIGEM_ID) ' +
      'VALUES (:ID, :COD_PEDIDO_PORTAL, :INICIO, :STATUS, :ORIGEM)';

    Query.ParamByName('ID').AsInteger :=
      FConnection.ExecSQLScalar(
        'SELECT GEN_ID(GEN_TENTATIVA, 1) FROM RDB$DATABASE'
      );

    Result := Query.ParamByName('ID').AsInteger;

    Query.ParamByName('COD_PEDIDO_PORTAL').AsInteger :=
      ACodigoPedidoPortal;

    Query.ParamByName('INICIO').AsDateTime := Now;
    Query.ParamByName('STATUS').AsString := 'EM_ANDAMENTO';

    if ATentativaOrigemID > 0 then
      Query.ParamByName('ORIGEM').AsInteger :=
        ATentativaOrigemID
    else
      Query.ParamByName('ORIGEM').Clear;

    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TImportacaoRepository.FinalizarTentativa(
  AID: Integer;
  const AStatus, AMensagem: string
);
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'UPDATE IMPORTACAO_TENTATIVA ' +
      'SET STATUS = :STATUS, FIM = :FIM, MENSAGEM = :MENSAGEM ' +
      'WHERE ID = :ID';

    Query.ParamByName('STATUS').AsString := AStatus;
    Query.ParamByName('FIM').AsDateTime := Now;
    Query.ParamByName('MENSAGEM').AsString := AMensagem;
    Query.ParamByName('ID').AsInteger := AID;

    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

function TImportacaoRepository.ConsultarHistorico: TFDQuery;
begin
  Result := TFDQuery.Create(nil);

  try
    Result.Connection := FConnection;

    Result.SQL.Text :=
      'SELECT ' +
      '  ID, ' +
      '  COD_PEDIDO_PORTAL, ' +
      '  INICIO, ' +
      '  FIM, ' +
      '  STATUS, ' +
      '  MENSAGEM, ' +
      '  TENTATIVA_ORIGEM_ID ' +
      'FROM IMPORTACAO_TENTATIVA ' +
      'ORDER BY INICIO DESC, COD_PEDIDO_PORTAL, ID DESC';

    Result.Open;

  except
    Result.Free;
    raise;
  end;
end;

end.
