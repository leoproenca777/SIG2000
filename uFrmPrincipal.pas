unit uFrmPrincipal;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  uDM,
  uImportacaoService,
  System.JSON;

type
  TForm1 = class(TForm)
    btnImportar: TButton;

    procedure btnImportarClick(Sender: TObject);
  private
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.btnImportarClick(Sender: TObject);
var
  LService: TImportacaoService;
  LCarrinho: TJSONObject;
  LCodigoCarrinho: Integer;
  LEntrada: string;
begin
  LEntrada := InputBox(
    'Importação de pedidos',
    'Informe o ID do carrinho:',
    '1'
  );

  if LEntrada.Trim = '' then
    Exit;

  if not TryStrToInt(LEntrada, LCodigoCarrinho) then
  begin
    ShowMessage('Informe um ID de carrinho válido.');
    Exit;
  end;

  if LCodigoCarrinho <= 0 then
  begin
    ShowMessage('O ID do carrinho deve ser maior que zero.');
    Exit;
  end;

  LService := TImportacaoService.Create(dmDados.FDConnection);
  try
    LCarrinho := LService.ImportarCarrinho(LCodigoCarrinho);
    try
      LService.ExibirDadosCarrinho(LCarrinho);
    finally
      LCarrinho.Free;
    end;
  finally
    LService.Free;
  end;
end;

end.
