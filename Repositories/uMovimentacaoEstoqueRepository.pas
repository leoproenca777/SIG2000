unit uMovimentacaoEstoqueRepository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  uMovimentacaoEstoque,
  FireDAC.Stan.Param;

type
  TMovimentacaoEstoqueRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);

    procedure Gravar(AMovimentacao: TMovimentacaoEstoque);

    function Listar(
      ACodigoPortal: Integer = 0;
      ADescricao: string = '';
      ATipo: string = '';
      AFiltrarCodigo: Boolean = False
    ): TObjectList<TMovimentacaoEstoque>;
  end;

implementation

constructor TMovimentacaoEstoqueRepository.Create(
  AConnection: TFDConnection);
begin
  inherited Create;

  if AConnection = nil then
    raise Exception.Create('Conexão com o banco não foi informada.');

  FConnection := AConnection;
end;

procedure TMovimentacaoEstoqueRepository.Gravar(
  AMovimentacao: TMovimentacaoEstoque);
var
  Qry: TFDQuery;
begin
  if AMovimentacao = nil then
    raise Exception.Create('Movimentação não informada.');

  if AMovimentacao.ProdutoID <= 0 then
    raise Exception.Create('Produto inválido.');

  if AMovimentacao.Quantidade <= 0 then
    raise Exception.Create('A quantidade deve ser maior que zero.');

  if Trim(AMovimentacao.Tipo) = '' then
    raise Exception.Create('Tipo de movimentação não informado.');

  if Trim(AMovimentacao.Motivo) = '' then
    raise Exception.Create('Motivo da movimentação não informado.');

  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := FConnection;

    Qry.SQL.Text :=
      'INSERT INTO MOVIMENTO_ESTOQUE ( ' +
      '  ID, ' +
      '  PRODUTO_ID, ' +
      '  DATA_HORA, ' +
      '  TIPO, ' +
      '  QUANTIDADE, ' +
      '  MOTIVO, ' +
      '  FISICO_ANTERIOR, ' +
      '  FISICO_POSTERIOR ' +
      ') VALUES ( ' +
      '  GEN_ID(GEN_MOVIMENTO, 1), ' +
      '  :PRODUTO_ID, ' +
      '  CURRENT_TIMESTAMP, ' +
      '  :TIPO, ' +
      '  :QUANTIDADE, ' +
      '  :MOTIVO, ' +
      '  :FISICO_ANTERIOR, ' +
      '  :FISICO_POSTERIOR ' +
      ')';

    Qry.ParamByName('PRODUTO_ID').AsInteger :=
      AMovimentacao.ProdutoID;

    Qry.ParamByName('TIPO').AsString :=
      UpperCase(Trim(AMovimentacao.Tipo));

    Qry.ParamByName('QUANTIDADE').AsInteger :=
      AMovimentacao.Quantidade;

    Qry.ParamByName('MOTIVO').AsString :=
      AMovimentacao.Motivo;

    Qry.ParamByName('FISICO_ANTERIOR').AsInteger :=
      AMovimentacao.FisicoAnterior;

    Qry.ParamByName('FISICO_POSTERIOR').AsInteger :=
      AMovimentacao.FisicoPosterior;

    Qry.ExecSQL;
  finally
    Qry.Free;
  end;
end;

function TMovimentacaoEstoqueRepository.Listar(
  ACodigoPortal: Integer;
  ADescricao: string;
  ATipo: string;
  AFiltrarCodigo: Boolean
): TObjectList<TMovimentacaoEstoque>;
var
  Qry: TFDQuery;
  Movimentacao: TMovimentacaoEstoque;
begin
  Result := TObjectList<TMovimentacaoEstoque>.Create(True);

  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := FConnection;

    Qry.SQL.Text :=
      'SELECT ' +
      '  M.ID, ' +
      '  M.PRODUTO_ID, ' +
      '  P.COD_PORTAL, ' +
      '  P.DESCRICAO, ' +
      '  M.DATA_HORA, ' +
      '  M.TIPO, ' +
      '  M.QUANTIDADE, ' +
      '  M.MOTIVO, ' +
      '  M.FISICO_ANTERIOR, ' +
      '  M.FISICO_POSTERIOR ' +
      'FROM MOVIMENTO_ESTOQUE M ' +
      'INNER JOIN PRODUTO P ON P.ID = M.PRODUTO_ID ' +
      'WHERE 1 = 1 ';

    // Agora o filtro pode pesquisar também o código 0.
    if AFiltrarCodigo then
      Qry.SQL.Add('AND P.COD_PORTAL = :COD_PORTAL ');

    if Trim(ADescricao) <> '' then
      Qry.SQL.Add('AND P.DESCRICAO CONTAINING :DESCRICAO ');

    if Trim(ATipo) <> '' then
      Qry.SQL.Add('AND M.TIPO = :TIPO ');

    Qry.SQL.Add(
      'ORDER BY M.DATA_HORA DESC, M.ID DESC'
    );

    if AFiltrarCodigo then
      Qry.ParamByName('COD_PORTAL').AsInteger :=
        ACodigoPortal;

    if Trim(ADescricao) <> '' then
      Qry.ParamByName('DESCRICAO').AsString :=
        Trim(ADescricao);

    if Trim(ATipo) <> '' then
      Qry.ParamByName('TIPO').AsString :=
        UpperCase(Trim(ATipo));

    Qry.Open;

    while not Qry.Eof do
    begin
      Movimentacao := TMovimentacaoEstoque.Create;

      Movimentacao.ID :=
        Qry.FieldByName('ID').AsInteger;

      Movimentacao.ProdutoID :=
        Qry.FieldByName('PRODUTO_ID').AsInteger;

      Movimentacao.CodigoPortal :=
        Qry.FieldByName('COD_PORTAL').AsInteger;

      Movimentacao.DescricaoProduto :=
        Qry.FieldByName('DESCRICAO').AsString;

      Movimentacao.DataHora :=
        Qry.FieldByName('DATA_HORA').AsDateTime;

      Movimentacao.Tipo :=
        Qry.FieldByName('TIPO').AsString;

      Movimentacao.Quantidade :=
        Qry.FieldByName('QUANTIDADE').AsInteger;

      Movimentacao.Motivo :=
        Qry.FieldByName('MOTIVO').AsString;

      Movimentacao.FisicoAnterior :=
        Qry.FieldByName('FISICO_ANTERIOR').AsInteger;

      Movimentacao.FisicoPosterior :=
        Qry.FieldByName('FISICO_POSTERIOR').AsInteger;

      Result.Add(Movimentacao);

      Qry.Next;
    end;

  finally
    Qry.Free;
  end;
end;

end.
