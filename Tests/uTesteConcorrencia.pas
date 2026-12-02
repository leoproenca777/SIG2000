unit uTesteConcorrencia;

interface

uses
  System.SysUtils,
  System.Classes,
  System.StrUtils,
  System.SyncObjs,
  FireDAC.Comp.Client,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Param,
  FireDAC.Phys,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.DApt,
  uImportacaoService,
  System.JSON;

type
  TResultadoReserva = record
    Sucesso: Boolean;
    Mensagem: string;
  end;

  TResultadoImportacao = record
    RetornoRecebido: Boolean;
    Mensagem: string;
  end;

  TThreadReserva = class(TThread)
  private
    FParams: TStringList;
    FEventoInicio: TEvent;
    FProdutoID: Integer;
    FQuantidade: Integer;
    FResultado: TResultadoReserva;

    function EhConflitoConcorrencia(
      const AMensagem: string
    ): Boolean;

  protected
    procedure Execute; override;

  public
    constructor Create(
      AParams: TStrings;
      AEventoInicio: TEvent;
      AProdutoID: Integer;
      AQuantidade: Integer
    );

    destructor Destroy; override;

    property Resultado: TResultadoReserva read FResultado;
  end;

  TThreadImportacao = class(TThread)
  private
    FParams: TStringList;
    FEventoInicio: TEvent;
    FCarrinhoID: Integer;
    FResultado: TResultadoImportacao;

  protected
    procedure Execute; override;

  public
    constructor Create(
      AParams: TStrings;
      AEventoInicio: TEvent;
      ACarrinhoID: Integer
    );

    destructor Destroy; override;

    property Resultado: TResultadoImportacao read FResultado;
  end;

implementation

{ TThreadReserva }

constructor TThreadReserva.Create(
  AParams: TStrings;
  AEventoInicio: TEvent;
  AProdutoID: Integer;
  AQuantidade: Integer
);
begin
  inherited Create(True);

  FreeOnTerminate := False;

  FParams := TStringList.Create;
  FParams.Assign(AParams);

  FEventoInicio := AEventoInicio;
  FProdutoID := AProdutoID;
  FQuantidade := AQuantidade;

  FResultado.Sucesso := False;
  FResultado.Mensagem := '';
end;

destructor TThreadReserva.Destroy;
begin
  FParams.Free;
  inherited;
end;

function TThreadReserva.EhConflitoConcorrencia(
  const AMensagem: string
): Boolean;
begin
  Result :=
    ContainsText(
      AMensagem,
      'update conflicts with concurrent update'
    );
end;

procedure TThreadReserva.Execute;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  LinhasAfetadas: Integer;
begin
  FResultado.Sucesso := False;
  FResultado.Mensagem := '';

  Conn := TFDConnection.Create(nil);
  Query := TFDQuery.Create(nil);

  try
    try
      Conn.LoginPrompt := False;
      Conn.Params.Assign(FParams);
      Conn.Connected := True;

      Query.Connection := Conn;

      // Aguarda a liberação simultânea das duas threads.
      FEventoInicio.WaitFor(INFINITE);

      Conn.StartTransaction;

      try
        Query.SQL.Text :=
          'UPDATE ESTOQUE ' +
          'SET QTD_RESERVADA = QTD_RESERVADA + :QUANTIDADE_SET ' +
          'WHERE PRODUTO_ID = :PRODUTO_ID ' +
          'AND (QTD_FISICA - QTD_RESERVADA) >= :QUANTIDADE_CHECK';

        Query.ParamByName('QUANTIDADE_SET').AsInteger :=
          FQuantidade;

        Query.ParamByName('PRODUTO_ID').AsInteger :=
          FProdutoID;

        Query.ParamByName('QUANTIDADE_CHECK').AsInteger :=
          FQuantidade;

        Query.ExecSQL;

        LinhasAfetadas := Query.RowsAffected;

        if LinhasAfetadas > 0 then
        begin
          Conn.Commit;

          FResultado.Sucesso := True;
          FResultado.Mensagem :=
            'Reserva realizada com sucesso.';
        end
        else
        begin
          Conn.Rollback;

          FResultado.Sucesso := False;
          FResultado.Mensagem :=
            'Estoque insuficiente para a reserva.';
        end;

      except
        on E: Exception do
        begin
          if Conn.InTransaction then
            Conn.Rollback;

          FResultado.Sucesso := False;

          if EhConflitoConcorrencia(E.Message) then
          begin
            FResultado.Mensagem :=
              'Estoque insuficiente para a reserva.';
          end
          else
          begin
            FResultado.Mensagem :=
              'Erro ao realizar reserva: ' + E.Message;
          end;
        end;
      end;

    except
      on E: Exception do
      begin
        if Conn.InTransaction then
          Conn.Rollback;

        FResultado.Sucesso := False;
        FResultado.Mensagem :=
          'Erro na conexão: ' + E.Message;
      end;
    end;

  finally
    Query.Free;
    Conn.Free;
  end;
end;

{ TThreadImportacao }

constructor TThreadImportacao.Create(
  AParams: TStrings;
  AEventoInicio: TEvent;
  ACarrinhoID: Integer
);
begin
  inherited Create(True);

  FreeOnTerminate := False;

  FParams := TStringList.Create;
  FParams.Assign(AParams);

  FEventoInicio := AEventoInicio;
  FCarrinhoID := ACarrinhoID;

  FResultado.RetornoRecebido := False;
  FResultado.Mensagem := '';
end;

destructor TThreadImportacao.Destroy;
begin
  FParams.Free;
  inherited;
end;

procedure TThreadImportacao.Execute;
var
  Conn: TFDConnection;
  Servico: TImportacaoService;
  Carrinho: TJSONObject;
begin
  FResultado.RetornoRecebido := False;
  FResultado.Mensagem := '';

  Conn := TFDConnection.Create(nil);
  Servico := nil;
  Carrinho := nil;

  try
    try
      // Cada thread utiliza sua própria conexão.
      Conn.LoginPrompt := False;
      Conn.Params.Assign(FParams);
      Conn.Connected := True;

      // Cada thread também possui sua própria instância do serviço.
      Servico := TImportacaoService.Create(Conn);

      // Aguarda as duas threads estarem prontas.
      FEventoInicio.WaitFor(INFINITE);

      // As duas tentam importar o mesmo carrinho.
      Carrinho := Servico.ImportarCarrinho(FCarrinhoID);

      FResultado.RetornoRecebido := Carrinho <> nil;

      if FResultado.RetornoRecebido then
        FResultado.Mensagem :=
          'A rotina retornou os dados do carrinho.'
      else
        FResultado.Mensagem :=
          'A rotina não retornou o carrinho. Consulte o histórico da tentativa.';

    except
      on E: Exception do
      begin
        FResultado.RetornoRecebido := False;
        FResultado.Mensagem :=
          'Erro na thread de importação: ' + E.Message;
      end;
    end;

  finally
    Carrinho.Free;
    Servico.Free;
    Conn.Free;
  end;
end;

end.
