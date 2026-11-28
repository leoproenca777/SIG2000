unit uCliente;

interface

uses
  System.SysUtils;

type
  TCliente = class
  private
    FID: Integer;
    FCodigoPortal: Integer;
    FNome: string;

    function GetID: Integer;
    procedure SetID(const Value: Integer);

    function GetCodigoPortal: Integer;
    procedure SetCodigoPortal(const Value: Integer);

    function GetNome: string;
    procedure SetNome(const Value: string);
  public
    constructor Create(AID, ACodigoPortal: Integer; const ANome: string);

    property ID: Integer read GetID write SetID;
    property CodigoPortal: Integer read GetCodigoPortal write SetCodigoPortal;
    property Nome: string read GetNome write SetNome;
  end;

implementation

{ TCliente }

constructor TCliente.Create(AID, ACodigoPortal: Integer; const ANome: string);
begin
  inherited Create;

  FID := AID;
  FCodigoPortal := ACodigoPortal;
  SetNome(ANome);
end;

function TCliente.GetID: Integer;
begin
  Result := FID;
end;

procedure TCliente.SetID(const Value: Integer);
begin
  FID := Value;
end;

function TCliente.GetCodigoPortal: Integer;
begin
  Result := FCodigoPortal;
end;

procedure TCliente.SetCodigoPortal(const Value: Integer);
begin
  FCodigoPortal := Value;
end;

function TCliente.GetNome: string;
begin
  Result := FNome;
end;

procedure TCliente.SetNome(const Value: string);
begin
  if Trim(Value).IsEmpty then
    raise Exception.Create('O nome do cliente não pode ser vazio.');

  FNome := Trim(Value);
end;

end.
