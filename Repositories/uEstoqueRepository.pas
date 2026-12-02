unit uEstoqueRepository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB,
  uEstoque;

type
  TEstoqueRepository = class
  private
    FConnection: TFDConnection;

    procedure ValidarQuantidade(AQuantidade: Integer);
    procedure ValidarMotivo(const AMotivo: string);

  public
    constructor Create(AConnection: TFDConnection);

    function ListarTodos: TObjectList<TEstoque>;

    function ReservarEstoque(
      AProdutoID, AQuantidade: Integer): Boolean;

    function ConsultarEstoque(
      AProdutoID: Integer;
      out AQtdFisica, AQtdReservada: Integer): Boolean;

    procedure EntradaEstoque(
      AProdutoID, AQuantidade: Integer;
      const AMotivo: string);

    procedure SaidaEstoque(
      AProdutoID, AQuantidade: Integer;
      const AMotivo: string);

    procedure AjustarEstoque(
      AProdutoID, ANovaQuantidade: Integer;
      const AMotivo: string);
  end;

implementation

uses
  uMovimentacaoEstoque,
  uMovimentacaoEstoqueRepository;

constructor TEstoqueRepository.Create(
  AConnection: TFDConnection);
begin
  inherited Create;

  if not Assigned(AConnection) then
    raise Exception.Create(
      'A conexão com o banco de dados não foi informada.');

  FConnection := AConnection;
end;

procedure TEstoqueRepository.ValidarQuantidade(
  AQuantidade: Integer);
begin
  if AQuantidade <= 0 then
    raise Exception.Create(
      'A quantidade deve ser maior que zero.');
end;

procedure TEstoqueRepository.ValidarMotivo(
  const AMotivo: string);
begin
  if Trim(AMotivo) = '' then
    raise Exception.Create(
      'O motivo da movimentação é obrigatório.');

  if Length(Trim(AMotivo)) > 200 then
    raise Exception.Create(
      'O motivo deve possuir no máximo 200 caracteres.');
end;

function TEstoqueRepository.ListarTodos:
  TObjectList<TEstoque>;
var
  Query: TFDQuery;
begin
  Result := TObjectList<TEstoque>.Create(True);
  Query := TFDQuery.Create(nil);

  try
    try
      Query.Connection := FConnection;

      Query.SQL.Text :=
        'SELECT ' +
        'P.ID AS PRODUTO_ID, ' +
        'P.COD_PORTAL, ' +
        'P.DESCRICAO, ' +
        'COALESCE(E.QTD_FISICA, 0) AS QTD_FISICA, ' +
        'COALESCE(E.QTD_RESERVADA, 0) AS QTD_RESERVADA ' +
        'FROM PRODUTO P ' +
        'LEFT JOIN ESTOQUE E ON E.PRODUTO_ID = P.ID ' +
        'ORDER BY P.COD_PORTAL';

      Query.Open;

      while not Query.Eof do
      begin
        Result.Add(
          TEstoque.Create(
            Query.FieldByName('PRODUTO_ID').AsInteger,
            Query.FieldByName('COD_PORTAL').AsInteger,
            Query.FieldByName('DESCRICAO').AsString,
            Query.FieldByName('QTD_FISICA').AsInteger,
            Query.FieldByName('QTD_RESERVADA').AsInteger
          )
        );

        Query.Next;
      end;

    except
      Result.Free;
      raise;
    end;

  finally
    Query.Free;
  end;
end;

function TEstoqueRepository.ReservarEstoque(
  AProdutoID, AQuantidade: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;

  if (AProdutoID <= 0) or (AQuantidade <= 0) then
    Exit;

  Query := TFDQuery.Create(nil);

  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'UPDATE ESTOQUE ' +
      'SET QTD_RESERVADA = QTD_RESERVADA + :QUANTIDADE ' +
      'WHERE PRODUTO_ID = :PRODUTO_ID ' +
      'AND (QTD_FISICA - QTD_RESERVADA) >= :QUANTIDADE';

    Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
    Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;

    Query.ExecSQL;

    Result := Query.RowsAffected > 0;

  finally
    Query.Free;
  end;
end;

function TEstoqueRepository.ConsultarEstoque(
  AProdutoID: Integer;
  out AQtdFisica, AQtdReservada: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Result := False;
  AQtdFisica := 0;
  AQtdReservada := 0;

  Query := TFDQuery.Create(nil);

  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT QTD_FISICA, QTD_RESERVADA ' +
      'FROM ESTOQUE ' +
      'WHERE PRODUTO_ID = :PRODUTO_ID';

    Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
    Query.Open;

    if not Query.IsEmpty then
    begin
      AQtdFisica :=
        Query.FieldByName('QTD_FISICA').AsInteger;

      AQtdReservada :=
        Query.FieldByName('QTD_RESERVADA').AsInteger;

      Result := True;
    end;

  finally
    Query.Free;
  end;
end;

procedure TEstoqueRepository.EntradaEstoque(
  AProdutoID, AQuantidade: Integer;
  const AMotivo: string);
var
  Query: TFDQuery;
  Historico: TMovimentacaoEstoqueRepository;
  Movimentacao: TMovimentacaoEstoque;
  QtdAnterior: Integer;
  QtdPosterior: Integer;
begin
  if AProdutoID <= 0 then
    raise Exception.Create('Produto inválido.');

  ValidarQuantidade(AQuantidade);
  ValidarMotivo(AMotivo);

  Query := TFDQuery.Create(nil);
  Historico := TMovimentacaoEstoqueRepository.Create(FConnection);
  Movimentacao := TMovimentacaoEstoque.Create;

  try
    FConnection.StartTransaction;

    try
      Query.Connection := FConnection;

      // Consulta o saldo físico anterior.
      Query.SQL.Text :=
        'SELECT QTD_FISICA ' +
        'FROM ESTOQUE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID';

      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.Open;

      if Query.IsEmpty then
        QtdAnterior := 0
      else
        QtdAnterior :=
          Query.FieldByName('QTD_FISICA').AsInteger;

      Query.Close;

      QtdPosterior := QtdAnterior + AQuantidade;

      // Atualiza o estoque existente.
      Query.SQL.Text :=
        'UPDATE ESTOQUE ' +
        'SET QTD_FISICA = QTD_FISICA + :QUANTIDADE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID';

      Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.ExecSQL;

      // Caso não exista registro de estoque, cria.
      if Query.RowsAffected = 0 then
      begin
        Query.SQL.Text :=
          'INSERT INTO ESTOQUE ' +
          '(PRODUTO_ID, QTD_FISICA, QTD_RESERVADA) ' +
          'VALUES (:PRODUTO_ID, :QUANTIDADE, 0)';

        Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
        Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;

        Query.ExecSQL;
      end;

      // Prepara o registro do histórico.
      Movimentacao.ProdutoID := AProdutoID;
      Movimentacao.Tipo := 'ENTRADA';
      Movimentacao.Quantidade := AQuantidade;
      Movimentacao.Motivo := Trim(AMotivo);
      Movimentacao.FisicoAnterior := QtdAnterior;
      Movimentacao.FisicoPosterior := QtdPosterior;

      // Grava o histórico dentro da mesma transação.
      Historico.Gravar(Movimentacao);

      FConnection.Commit;

    except
      FConnection.Rollback;
      raise;
    end;

  finally
    Movimentacao.Free;
    Historico.Free;
    Query.Free;
  end;
end;

procedure TEstoqueRepository.SaidaEstoque(
  AProdutoID, AQuantidade: Integer;
  const AMotivo: string);
var
  Query: TFDQuery;
  Historico: TMovimentacaoEstoqueRepository;
  Movimentacao: TMovimentacaoEstoque;
  QtdAnterior: Integer;
  QtdReservada: Integer;
  QtdPosterior: Integer;
begin
  if AProdutoID <= 0 then
    raise Exception.Create('Produto inválido.');

  ValidarQuantidade(AQuantidade);
  ValidarMotivo(AMotivo);

  Query := TFDQuery.Create(nil);
  Historico := TMovimentacaoEstoqueRepository.Create(FConnection);
  Movimentacao := TMovimentacaoEstoque.Create;

  try
    FConnection.StartTransaction;

    try
      Query.Connection := FConnection;

      // Consulta saldo físico e reservado.
      Query.SQL.Text :=
        'SELECT QTD_FISICA, QTD_RESERVADA ' +
        'FROM ESTOQUE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID';

      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.Open;

      if Query.IsEmpty then
        raise Exception.Create(
          'Produto sem registro de estoque.');

      QtdAnterior :=
        Query.FieldByName('QTD_FISICA').AsInteger;

      QtdReservada :=
        Query.FieldByName('QTD_RESERVADA').AsInteger;

      Query.Close;

      if (QtdAnterior - QtdReservada) < AQuantidade then
        raise Exception.Create(
          'Estoque disponível insuficiente para realizar a saída.');

      QtdPosterior := QtdAnterior - AQuantidade;

      // Atualiza respeitando as reservas.
      Query.SQL.Text :=
        'UPDATE ESTOQUE ' +
        'SET QTD_FISICA = QTD_FISICA - :QUANTIDADE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID ' +
        'AND (QTD_FISICA - QTD_RESERVADA) >= :QUANTIDADE';

      Query.ParamByName('QUANTIDADE').AsInteger := AQuantidade;
      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.ExecSQL;

      if Query.RowsAffected = 0 then
        raise Exception.Create(
          'Saída não realizada. Estoque disponível insuficiente.');

      // Registra a movimentação.
      Movimentacao.ProdutoID := AProdutoID;
      Movimentacao.Tipo := 'SAIDA';
      Movimentacao.Quantidade := AQuantidade;
      Movimentacao.Motivo := Trim(AMotivo);
      Movimentacao.FisicoAnterior := QtdAnterior;
      Movimentacao.FisicoPosterior := QtdPosterior;

      Historico.Gravar(Movimentacao);

      FConnection.Commit;

    except
      FConnection.Rollback;
      raise;
    end;

  finally
    Movimentacao.Free;
    Historico.Free;
    Query.Free;
  end;
end;

procedure TEstoqueRepository.AjustarEstoque(
  AProdutoID, ANovaQuantidade: Integer;
  const AMotivo: string);
var
  Query: TFDQuery;
  Historico: TMovimentacaoEstoqueRepository;
  Movimentacao: TMovimentacaoEstoque;
  QtdAnterior: Integer;
  QtdReservada: Integer;
  QtdMovimentada: Integer;
begin
  if AProdutoID <= 0 then
    raise Exception.Create('Produto inválido.');

  if ANovaQuantidade < 0 then
    raise Exception.Create(
      'A quantidade de estoque não pode ser negativa.');

  ValidarMotivo(AMotivo);

  Query := TFDQuery.Create(nil);
  Historico := TMovimentacaoEstoqueRepository.Create(FConnection);
  Movimentacao := TMovimentacaoEstoque.Create;

  try
    FConnection.StartTransaction;

    try
      Query.Connection := FConnection;

      // Consulta saldo atual.
      Query.SQL.Text :=
        'SELECT QTD_FISICA, QTD_RESERVADA ' +
        'FROM ESTOQUE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID';

      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.Open;

      if Query.IsEmpty then
        raise Exception.Create(
          'Produto sem registro de estoque.');

      QtdAnterior :=
        Query.FieldByName('QTD_FISICA').AsInteger;

      QtdReservada :=
        Query.FieldByName('QTD_RESERVADA').AsInteger;

      Query.Close;

      if ANovaQuantidade < QtdReservada then
        raise Exception.Create(
          'O ajuste não pode ser inferior à quantidade reservada.');

      if ANovaQuantidade = QtdAnterior then
        raise Exception.Create(
          'O estoque informado já corresponde ao saldo atual.');

      QtdMovimentada := Abs(ANovaQuantidade - QtdAnterior);

      // Ajusta o saldo físico.
      Query.SQL.Text :=
        'UPDATE ESTOQUE ' +
        'SET QTD_FISICA = :QUANTIDADE ' +
        'WHERE PRODUTO_ID = :PRODUTO_ID ' +
        'AND QTD_RESERVADA <= :QUANTIDADE';

      Query.ParamByName('QUANTIDADE').AsInteger := ANovaQuantidade;
      Query.ParamByName('PRODUTO_ID').AsInteger := AProdutoID;
      Query.ExecSQL;

      if Query.RowsAffected = 0 then
        raise Exception.Create(
          'Ajuste não realizado. Verifique o estoque reservado.');

      // Registra o ajuste.
      Movimentacao.ProdutoID := AProdutoID;
      Movimentacao.Tipo := 'AJUSTE';
      Movimentacao.Quantidade := QtdMovimentada;
      Movimentacao.Motivo := Trim(AMotivo);
      Movimentacao.FisicoAnterior := QtdAnterior;
      Movimentacao.FisicoPosterior := ANovaQuantidade;

      Historico.Gravar(Movimentacao);

      FConnection.Commit;

    except
      FConnection.Rollback;
      raise;
    end;

  finally
    Movimentacao.Free;
    Historico.Free;
    Query.Free;
  end;
end;

end.
