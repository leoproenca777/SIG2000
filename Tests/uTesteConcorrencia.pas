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
  FireDAC.DApt;

type
  TResultadoReserva = record
    Sucesso: Boolean;
    Mensagem: string;
  end;

  TThreadReserva = class(TThread)
  private
    FParams: TStringList;
    FEventoInicio: TEvent;
    FProdutoID: Integer;
    FQuantidade: Integer;
    FResultado: TResultadoReserva;

    function EhConflitoConcorrencia(const AMensagem: string): Boolean;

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

implementation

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

end.
