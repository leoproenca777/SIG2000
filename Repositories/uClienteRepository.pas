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
    function ListarClientes(ACodigo: Integer; ANome: string): TFDQuery;
    function CadastrarCliente(ANome: string; ACodigoPortal: Integer): Integer;

    procedure AtualizarCliente(AID: Integer; ANome: string;
      ACodigoPortal: Integer);
    procedure ExcluirCliente(AID: Integer);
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
      Result := TCliente.Create(
        Query.FieldByName('ID').AsInteger,
        Query.FieldByName('COD_PORTAL').AsInteger,
        Query.FieldByName('NOME').AsString
      );
  finally
    Query.Free;
  end;
end;

function TClienteRepository.ListarClientes(
  ACodigo: Integer; ANome: string): TFDQuery;
begin
  Result := TFDQuery.Create(nil);

  try
    Result.Connection := FConnection;

    Result.SQL.Text :=
      'SELECT ID, COD_PORTAL, NOME ' +
      'FROM CLIENTE ' +
      'WHERE 1 = 1 ';

    if ACodigo > 0 then
      Result.SQL.Add(
        'AND (ID = :CODIGO OR COD_PORTAL = :CODIGO) '
      );

    if Trim(ANome) <> '' then
      Result.SQL.Add(
        'AND NOME CONTAINING :NOME '
      );

    Result.SQL.Add('ORDER BY COD_PORTAL ASC');

    if ACodigo > 0 then
      Result.ParamByName('CODIGO').AsInteger := ACodigo;

    if Trim(ANome) <> '' then
      Result.ParamByName('NOME').AsString := Trim(ANome);

    Result.Open;

  except
    Result.Free;
    raise;
  end;
end;

function TClienteRepository.CadastrarCliente(
  ANome: string; ACodigoPortal: Integer): Integer;
var
  Query: TFDQuery;
begin
  ANome := Trim(ANome);

  if ANome = '' then
    raise Exception.Create('Informe o nome do cliente.');

  if Length(ANome) > 100 then
    raise Exception.Create('O nome deve possuir no máximo 100 caracteres.');

  if ACodigoPortal <= 0 then
    raise Exception.Create('O código do portal deve ser maior que zero.');

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID ' +
      'FROM CLIENTE ' +
      'WHERE COD_PORTAL = :COD_PORTAL';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.Open;

    if not Query.IsEmpty then
      raise Exception.Create(
        'Já existe um cliente com esse código do portal.'
      );

    Query.Close;

    Result := FConnection.ExecSQLScalar(
      'SELECT GEN_ID(GEN_CLIENTE, 1) FROM RDB$DATABASE'
    );

    Query.SQL.Text :=
      'INSERT INTO CLIENTE (ID, COD_PORTAL, NOME) ' +
      'VALUES (:ID, :COD_PORTAL, :NOME)';

    Query.ParamByName('ID').AsInteger := Result;
    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.ParamByName('NOME').AsString := ANome;

    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TClienteRepository.AtualizarCliente(
  AID: Integer; ANome: string; ACodigoPortal: Integer);
var
  Query: TFDQuery;
begin
  ANome := Trim(ANome);

  if AID <= 0 then
    raise Exception.Create('Cliente inválido.');

  if ANome = '' then
    raise Exception.Create('Informe o nome do cliente.');

  if Length(ANome) > 100 then
    raise Exception.Create('O nome deve possuir no máximo 100 caracteres.');

  if ACodigoPortal <= 0 then
    raise Exception.Create('O código do portal deve ser maior que zero.');

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID ' +
      'FROM CLIENTE ' +
      'WHERE COD_PORTAL = :COD_PORTAL ' +
      'AND ID <> :ID';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.ParamByName('ID').AsInteger := AID;
    Query.Open;

    if not Query.IsEmpty then
      raise Exception.Create(
        'Já existe outro cliente com esse código do portal.'
      );

    Query.Close;

    Query.SQL.Text :=
      'UPDATE CLIENTE ' +
      'SET COD_PORTAL = :COD_PORTAL, ' +
      '    NOME = :NOME ' +
      'WHERE ID = :ID';

    Query.ParamByName('COD_PORTAL').AsInteger := ACodigoPortal;
    Query.ParamByName('NOME').AsString := ANome;
    Query.ParamByName('ID').AsInteger := AID;

    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

procedure TClienteRepository.ExcluirCliente(AID: Integer);
var
  Query: TFDQuery;
begin
  if AID <= 0 then
    raise Exception.Create('Cliente inválido.');

  Query := TFDQuery.Create(nil);
  try
    Query.Connection := FConnection;

    Query.SQL.Text :=
      'SELECT ID ' +
      'FROM PEDIDO ' +
      'WHERE CLIENTE_ID = :CLIENTE_ID';

    Query.ParamByName('CLIENTE_ID').AsInteger := AID;
    Query.Open;

    if not Query.IsEmpty then
      raise Exception.Create(
        'Este cliente possui pedidos vinculados e não pode ser excluído.'
      );

    Query.Close;

    Query.SQL.Text :=
      'DELETE FROM CLIENTE ' +
      'WHERE ID = :ID';

    Query.ParamByName('ID').AsInteger := AID;
    Query.ExecSQL;
  finally
    Query.Free;
  end;
end;

end.
