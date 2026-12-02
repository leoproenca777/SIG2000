unit uProdutoRepository;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  uProduto;

type
  TProdutoRepository = class
  private
    FConnection: TFDConnection;

    procedure ValidarProduto(AProduto: TProduto);
    function GerarID: Integer;
  public
    constructor Create(AConnection: TFDConnection);

    function ListarTodos: TObjectList<TProduto>;
    function BuscarPorDescricao(const ADescricao: string): TObjectList<TProduto>;
    function BuscarPorCodigoPortal(ACodigoPortal: Integer): TProduto;
    function CodigoPortalExiste(ACodigoPortal: Integer;
      AIDExcluir: Integer = 0): Boolean;

    function Inserir(AProduto: TProduto): Integer;
    procedure Atualizar(AProduto: TProduto);
    procedure Excluir(AID: Integer);
  end;

implementation

{ TProdutoRepository }

constructor TProdutoRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;

  if not Assigned(AConnection) then
    raise Exception.Create('A conexão com o banco de dados não foi informada.');

  FConnection := AConnection;
end;

function TProdutoRepository.GerarID: Integer;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT GEN_ID(GEN_PRODUTO, 1) AS ID ' +
      'FROM RDB$DATABASE';

    Query.Open;

    Result := Query.FieldByName('ID').AsInteger;

  finally
    Query.Free;
  end;
end;

procedure TProdutoRepository.ValidarProduto(AProduto: TProduto);
begin
  if not Assigned(AProduto) then
    raise Exception.Create('Produto não informado.');

  if AProduto.CodigoPortal <= 0 then
    raise Exception.Create('O código do portal deve ser maior que zero.');

  if Trim(AProduto.Descricao).IsEmpty then
    raise Exception.Create('A descrição do produto não pode ser vazia.');

  if CodigoPortalExiste(AProduto.CodigoPortal, AProduto.ID) then
    raise Exception.Create(
      'Já existe um produto cadastrado com este código do portal.'
    );
end;

function TProdutoRepository.ListarTodos: TObjectList<TProduto>;
var
  Query: TFDQuery;
begin
  Result := TObjectList<TProduto>.Create(True);

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID, COD_PORTAL, DESCRICAO ' +
      'FROM PRODUTO ' +
      'ORDER BY COD_PORTAL';

    Query.Open;

    while not Query.Eof do
    begin
      Result.Add(
        TProduto.Create(
          Query.FieldByName('ID').AsInteger,
          Query.FieldByName('COD_PORTAL').AsInteger,
          Query.FieldByName('DESCRICAO').AsString
        )
      );

      Query.Next;
    end;

  finally
    Query.Free;
  end;
end;

function TProdutoRepository.BuscarPorDescricao(
  const ADescricao: string): TObjectList<TProduto>;
var
  Query: TFDQuery;
begin
  Result := TObjectList<TProduto>.Create(True);

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID, COD_PORTAL, DESCRICAO ' +
      'FROM PRODUTO ' +
      'WHERE DESCRICAO LIKE :DESCRICAO ' +
      'ORDER BY DESCRICAO';

    Query.ParamByName('DESCRICAO').AsString :=
      '%' + Trim(ADescricao) + '%';

    Query.Open;

    while not Query.Eof do
    begin
      Result.Add(
        TProduto.Create(
          Query.FieldByName('ID').AsInteger,
          Query.FieldByName('COD_PORTAL').AsInteger,
          Query.FieldByName('DESCRICAO').AsString
        )
      );

      Query.Next;
    end;

  finally
    Query.Free;
  end;
end;

function TProdutoRepository.BuscarPorCodigoPortal(
  ACodigoPortal: Integer): TProduto;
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
    begin
      Result := TProduto.Create(
        Query.FieldByName('ID').AsInteger,
        Query.FieldByName('COD_PORTAL').AsInteger,
        Query.FieldByName('DESCRICAO').AsString
      );
    end;

  finally
    Query.Free;
  end;
end;

function TProdutoRepository.CodigoPortalExiste(
  ACodigoPortal: Integer;
  AIDExcluir: Integer): Boolean;
var
  Query: TFDQuery;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT COUNT(*) AS TOTAL ' +
      'FROM PRODUTO ' +
      'WHERE COD_PORTAL = :COD_PORTAL';

    if AIDExcluir > 0 then
      Query.SQL.Text :=
        Query.SQL.Text + ' AND ID <> :ID';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;

    if AIDExcluir > 0 then
      Query.ParamByName('ID').AsInteger := AIDExcluir;

    Query.Open;

    Result := Query.FieldByName('TOTAL').AsInteger > 0;

  finally
    Query.Free;
  end;
end;

function TProdutoRepository.Inserir(AProduto: TProduto): Integer;
var
  Query: TFDQuery;
  NovoID: Integer;
begin
  ValidarProduto(AProduto);

  NovoID := GerarID;

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'INSERT INTO PRODUTO (ID, COD_PORTAL, DESCRICAO) ' +
      'VALUES (:ID, :COD_PORTAL, :DESCRICAO)';

    Query.ParamByName('ID').AsInteger := NovoID;

    Query.ParamByName('COD_PORTAL').AsInteger :=
      AProduto.CodigoPortal;

    Query.ParamByName('DESCRICAO').AsString :=
      AProduto.Descricao;

    Query.ExecSQL;

    Result := NovoID;

  finally
    Query.Free;
  end;
end;

procedure TProdutoRepository.Atualizar(AProduto: TProduto);
var
  Query: TFDQuery;
begin
  if AProduto.ID <= 0 then
    raise Exception.Create('ID do produto inválido.');

  ValidarProduto(AProduto);

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'UPDATE PRODUTO ' +
      'SET COD_PORTAL = :COD_PORTAL, ' +
      '    DESCRICAO = :DESCRICAO ' +
      'WHERE ID = :ID';

    Query.ParamByName('COD_PORTAL').AsInteger :=
      AProduto.CodigoPortal;

    Query.ParamByName('DESCRICAO').AsString :=
      AProduto.Descricao;

    Query.ParamByName('ID').AsInteger :=
      AProduto.ID;

    Query.ExecSQL;

    if Query.RowsAffected = 0 then
      raise Exception.Create('Produto não encontrado para atualização.');

  finally
    Query.Free;
  end;
end;

procedure TProdutoRepository.Excluir(AID: Integer);
var
  Query: TFDQuery;
begin
  if AID <= 0 then
    raise Exception.Create('ID do produto inválido.');

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'DELETE FROM PRODUTO ' +
      'WHERE ID = :ID';

    Query.ParamByName('ID').AsInteger := AID;

    try
      Query.ExecSQL;

      if Query.RowsAffected = 0 then
        raise Exception.Create('Produto não encontrado.');

    except
      on E: Exception do
      begin
        if (Pos('FOREIGN KEY', UpperCase(E.Message)) > 0) or
           (Pos('CONSTRAINT', UpperCase(E.Message)) > 0) then
          raise Exception.Create(
            'Não é possível excluir este produto porque ele está ' +
            'vinculado a um pedido.'
          )
        else
          raise;
      end;
    end;

  finally
    Query.Free;
  end;
end;

end.
