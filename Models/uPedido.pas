unit uPedido;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  uPedidoItem;

type
  TPedido = class
  private
    FID: Integer;
    FCodigoPortal: Integer;
    FClienteID: Integer;
    FDataImportacao: TDateTime;
    FTotalLiquido: Currency;
    FItens: TObjectList<TPedidoItem>;

    function GetID: Integer;
    procedure SetID(const Value: Integer);

    function GetCodigoPortal: Integer;
    procedure SetCodigoPortal(const Value: Integer);

    function GetClienteID: Integer;
    procedure SetClienteID(const Value: Integer);

    function GetDataImportacao: TDateTime;
    procedure SetDataImportacao(const Value: TDateTime);

    function GetTotalLiquido: Currency;
    procedure SetTotalLiquido(const Value: Currency);

    function GetItens: TObjectList<TPedidoItem>;
  public
    constructor Create;
    destructor Destroy; override;

    property ID: Integer read GetID write SetID;
    property CodigoPortal: Integer read GetCodigoPortal write SetCodigoPortal;
    property ClienteID: Integer read GetClienteID write SetClienteID;
    property DataImportacao: TDateTime read GetDataImportacao write SetDataImportacao;
    property TotalLiquido: Currency read GetTotalLiquido write SetTotalLiquido;
    property Itens: TObjectList<TPedidoItem> read GetItens;
  end;

implementation

{ TPedido }

constructor TPedido.Create;
begin
  inherited Create;

  FItens := TObjectList<TPedidoItem>.Create(True);
  FDataImportacao := Now;
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited Destroy;
end;

function TPedido.GetID: Integer;
begin
  Result := FID;
end;

procedure TPedido.SetID(const Value: Integer);
begin
  FID := Value;
end;

function TPedido.GetCodigoPortal: Integer;
begin
  Result := FCodigoPortal;
end;

procedure TPedido.SetCodigoPortal(const Value: Integer);
begin
  FCodigoPortal := Value;
end;

function TPedido.GetClienteID: Integer;
begin
  Result := FClienteID;
end;

procedure TPedido.SetClienteID(const Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('O ID do cliente é inválido.');

  FClienteID := Value;
end;

function TPedido.GetDataImportacao: TDateTime;
begin
  Result := FDataImportacao;
end;

procedure TPedido.SetDataImportacao(const Value: TDateTime);
begin
  FDataImportacao := Value;
end;

function TPedido.GetTotalLiquido: Currency;
begin
  Result := FTotalLiquido;
end;

procedure TPedido.SetTotalLiquido(const Value: Currency);
begin
  if Value < 0 then
    raise Exception.Create('O total líquido não pode ser negativo.');

  FTotalLiquido := Value;
end;

function TPedido.GetItens: TObjectList<TPedidoItem>;
begin
  Result := FItens;
end;

end.
