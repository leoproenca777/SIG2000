unit uPedidoItem;

interface

uses
  System.SysUtils;

type
  TPedidoItem = class
  private
    FSequencia: Integer;
    FProdutoID: Integer;
    FQuantidade: Integer;
    FPrecoUnitario: Currency;
    FTotalLiquido: Currency;

    function GetSequencia: Integer;
    procedure SetSequencia(const Value: Integer);

    function GetProdutoID: Integer;
    procedure SetProdutoID(const Value: Integer);

    function GetQuantidade: Integer;
    procedure SetQuantidade(const Value: Integer);

    function GetPrecoUnitario: Currency;
    procedure SetPrecoUnitario(const Value: Currency);

    function GetTotalLiquido: Currency;
    procedure SetTotalLiquido(const Value: Currency);
  public
    constructor Create(ASequencia, AProdutoID, AQuantidade: Integer;
      APrecoUnitario, ATotalLiquido: Currency);

    property Sequencia: Integer read GetSequencia write SetSequencia;
    property ProdutoID: Integer read GetProdutoID write SetProdutoID;
    property Quantidade: Integer read GetQuantidade write SetQuantidade;
    property PrecoUnitario: Currency read GetPrecoUnitario write SetPrecoUnitario;
    property TotalLiquido: Currency read GetTotalLiquido write SetTotalLiquido;
  end;

implementation

{ TPedidoItem }

constructor TPedidoItem.Create(ASequencia, AProdutoID, AQuantidade: Integer;
  APrecoUnitario, ATotalLiquido: Currency);
begin
  inherited Create;

  Sequencia := ASequencia;
  ProdutoID := AProdutoID;
  Quantidade := AQuantidade;
  PrecoUnitario := APrecoUnitario;
  TotalLiquido := ATotalLiquido;
end;

function TPedidoItem.GetSequencia: Integer;
begin
  Result := FSequencia;
end;

procedure TPedidoItem.SetSequencia(const Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('A sequência do item deve ser maior que zero.');

  FSequencia := Value;
end;

function TPedidoItem.GetProdutoID: Integer;
begin
  Result := FProdutoID;
end;

procedure TPedidoItem.SetProdutoID(const Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('O ID do produto é inválido.');

  FProdutoID := Value;
end;

function TPedidoItem.GetQuantidade: Integer;
begin
  Result := FQuantidade;
end;

procedure TPedidoItem.SetQuantidade(const Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('A quantidade deve ser maior que zero.');

  FQuantidade := Value;
end;

function TPedidoItem.GetPrecoUnitario: Currency;
begin
  Result := FPrecoUnitario;
end;

procedure TPedidoItem.SetPrecoUnitario(const Value: Currency);
begin
  if Value < 0 then
    raise Exception.Create('O preço unitário não pode ser negativo.');

  FPrecoUnitario := Value;
end;

function TPedidoItem.GetTotalLiquido: Currency;
begin
  Result := FTotalLiquido;
end;

procedure TPedidoItem.SetTotalLiquido(const Value: Currency);
begin
  if Value < 0 then
    raise Exception.Create('O total líquido não pode ser negativo.');

  FTotalLiquido := Value;
end;

end.
