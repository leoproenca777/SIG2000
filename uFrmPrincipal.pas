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
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.btnImportarClick(Sender: TObject);
var
  LService: TImportacaoService;
  LCarrinho: TJSONObject;
begin
  LService := TImportacaoService.Create(dmDados.FDConnection);
  try
    LCarrinho := LService.ImportarCarrinho(1);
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
