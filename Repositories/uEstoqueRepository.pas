unit uEstoqueRepository;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Param,
  Data.DB;

type
  TEstoqueRepository = class
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);
    function ReservarEstoque(AProdutoID, AQuantidade: Integer): Boolean;
    function ConsultarEstoque(AProdutoID: Integer;
      out AQtdFisica, AQtdReservada: Integer): Boolean;
  end;

implementation

constructor TEstoqueRepository.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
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

function TEstoqueRepository.ConsultarEstoque(AProdutoID: Integer;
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
      AQtdFisica := Query.FieldByName('QTD_FISICA').AsInteger;
      AQtdReservada := Query.FieldByName('QTD_RESERVADA').AsInteger;
      Result := True;
    end;
  finally
    Query.Free;
  end;
end;

end.

