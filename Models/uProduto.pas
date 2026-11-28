unit uProduto;

interface

uses
  System.SysUtils;

type
  TProduto = class
  private
    FID: Integer;
    FCodigoPortal: Integer;
    FDescricao: string;

    function GetID: Integer;
    procedure SetID(const Value: Integer);

    function GetCodigoPortal: Integer;
    procedure SetCodigoPortal(const Value: Integer);

    function GetDescricao: string;
    procedure SetDescricao(const Value: string);
  public
    constructor Create(AID, ACodigoPortal: Integer; const ADescricao: string);

    property ID: Integer read GetID write SetID;
    property CodigoPortal: Integer read GetCodigoPortal write SetCodigoPortal;
    property Descricao: string read GetDescricao write SetDescricao;
  end;

implementation

{ TProduto }

constructor TProduto.Create(AID, ACodigoPortal: Integer; const ADescricao: string);
begin
  inherited Create;

  FID := AID;
  FCodigoPortal := ACodigoPortal;
  SetDescricao(ADescricao);
end;

function TProduto.GetID: Integer;
begin
  Result := FID;
end;

procedure TProduto.SetID(const Value: Integer);
begin
  FID := Value;
end;

function TProduto.GetCodigoPortal: Integer;
begin
  Result := FCodigoPortal;
end;

procedure TProduto.SetCodigoPortal(const Value: Integer);
begin
  FCodigoPortal := Value;
end;

function TProduto.GetDescricao: string;
begin
  Result := FDescricao;
end;

procedure TProduto.SetDescricao(const Value: string);
begin
  if Trim(Value).IsEmpty then
    raise Exception.Create('A descrição do produto não pode ser vazia.');

  FDescricao := Trim(Value);
end;

end.
