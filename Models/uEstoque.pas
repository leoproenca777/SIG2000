unit uEstoque;

interface

type
  TTipoMovimentacaoEstoque = (
    tmeEntrada,
    tmeSaida,
    tmeAjuste
  );

  TEstoque = class
  private
    FProdutoID: Integer;
    FCodigoPortal: Integer;
    FDescricao: string;
    FQtdFisica: Integer;
    FQtdReservada: Integer;
    function GetQtdDisponivel: Integer;
  public
    constructor Create(
      AProdutoID: Integer;
      ACodigoPortal: Integer;
      ADescricao: string;
      AQtdFisica: Integer;
      AQtdReservada: Integer
    );

    property ProdutoID: Integer read FProdutoID;
    property CodigoPortal: Integer read FCodigoPortal;
    property Descricao: string read FDescricao;
    property QtdFisica: Integer read FQtdFisica;
    property QtdReservada: Integer read FQtdReservada;
    property QtdDisponivel: Integer read GetQtdDisponivel;
  end;

implementation

constructor TEstoque.Create(
  AProdutoID: Integer;
  ACodigoPortal: Integer;
  ADescricao: string;
  AQtdFisica: Integer;
  AQtdReservada: Integer
);
begin
  inherited Create;

  FProdutoID := AProdutoID;
  FCodigoPortal := ACodigoPortal;
  FDescricao := ADescricao;
  FQtdFisica := AQtdFisica;
  FQtdReservada := AQtdReservada;
end;

function TEstoque.GetQtdDisponivel: Integer;
begin
  Result := FQtdFisica - FQtdReservada;
end;

end.
