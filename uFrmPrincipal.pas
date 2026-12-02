unit uFrmPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  System.JSON, System.SyncObjs, System.UITypes,
  uDM, uImportacaoService, uTesteConcorrencia, Vcl.Menus;

type
  TfrmPrincipal = class(TForm)
    mmPrincipal: TMainMenu;
    mmImportacao: TMenuItem;
    Consulta1: TMenuItem;
    mmConsultaPedidos: TMenuItem;
    mmConsultaClientes: TMenuItem;
    mmConsultaProdutos: TMenuItem;
    mmConsultaEstoque: TMenuItem;
    mmConsultaHistoricoEstoque: TMenuItem;
    mmImportacaoPedido: TMenuItem;
    mmTesteConcorrencia: TMenuItem;

    procedure btnImportarClick(Sender: TObject);
    procedure mmConsultaPedidosClick(Sender: TObject);
    procedure mmConsultaClientesClick(Sender: TObject);
    procedure mmConsultaProdutosClick(Sender: TObject);
    procedure mmConsultaEstoqueClick(Sender: TObject);
    procedure mmConsultaHistoricoEstoqueClick(Sender: TObject);
    procedure mmImportacaoPedidoClick(Sender: TObject);
    procedure mmTesteConcorrenciaClick(Sender: TObject);
  private
  public
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

uses
  uFrmConsultaPedidos, uFrmConsultaClientes, uFrmCadastroCliente, uFrmConsultaProdutos, ufrmConsultaEstoque, uFrmHistoricoEstoque,
  uFrmImportacaoPedidos;

procedure TfrmPrincipal.btnImportarClick(Sender: TObject);
begin
  FrmImportacaoPedidos := TFrmImportacaoPedidos.Create(nil);
  try
    FrmImportacaoPedidos.ShowModal;
  finally
    FrmImportacaoPedidos.Free;
  end;
end;

procedure TfrmPrincipal.mmConsultaClientesClick(Sender: TObject);
begin
  frmConsultaClientes := TfrmConsultaClientes.Create(nil);
  try
    frmConsultaClientes.ShowModal;
  finally
    frmConsultaClientes.Free;
  end;
end;

procedure TfrmPrincipal.mmConsultaEstoqueClick(Sender: TObject);
begin
  frmConsultaEstoque := TfrmConsultaEstoque.Create(nil);
  try
    frmConsultaEstoque.ShowModal;
  finally
    frmConsultaEstoque.Free;
  end;
end;

procedure TfrmPrincipal.mmConsultaHistoricoEstoqueClick(Sender: TObject);
begin
  FrmHistoricoEstoque := TFrmHistoricoEstoque.Create(nil);
  try
    FrmHistoricoEstoque.ShowModal;
  finally
    FrmHistoricoEstoque.Free;
  end;
end;

procedure TfrmPrincipal.mmConsultaPedidosClick(Sender: TObject);
begin
  frmConsultaPedidos := TfrmConsultaPedidos.Create(nil);
  try
    frmConsultaPedidos.ShowModal;
  finally
    frmConsultaPedidos.Free;
  end;
end;

procedure TfrmPrincipal.mmConsultaProdutosClick(Sender: TObject);
begin
  frmConsultaProdutos := TfrmConsultaProdutos.Create(nil);
  try
    frmConsultaProdutos.ShowModal;
  finally
    frmConsultaProdutos.Free;
  end;
end;

procedure TfrmPrincipal.mmImportacaoPedidoClick(Sender: TObject);
begin
  FrmImportacaoPedidos := TFrmImportacaoPedidos.Create(nil);
  try
    FrmImportacaoPedidos.ShowModal;
  finally
    FrmImportacaoPedidos.Free;
  end;
end;

procedure TfrmPrincipal.mmTesteConcorrenciaClick(Sender: TObject);
var
  LParams: TStringList;
  LEventoInicio: TEvent;
  LThreadA: TThreadReserva;
  LThreadB: TThreadReserva;
  LResultadoA: TResultadoReserva;
  LResultadoB: TResultadoReserva;
  LTotalReservas: Integer;
begin
  LParams := TStringList.Create;
  LEventoInicio := TEvent.Create(nil, True, False, '');

  LThreadA := nil;
  LThreadB := nil;

  try
    // Copia os parâmetros da conexão já configurada.
    LParams.Assign(dmDados.FDConnection.Params);

    // Duas threads disputando o mesmo produto.
    // Cada uma tenta reservar 4 unidades.
    LThreadA := TThreadReserva.Create(
      LParams,
      LEventoInicio,
      2001,
      4
    );

    LThreadB := TThreadReserva.Create(
      LParams,
      LEventoInicio,
      2001,
      4
    );

    // Inicia as duas threads.
    LThreadA.Start;
    LThreadB.Start;

    // Libera as duas para executar simultaneamente.
    LEventoInicio.SetEvent;

    // Aguarda as duas finalizarem.
    LThreadA.WaitFor;
    LThreadB.WaitFor;

    // Captura os resultados.
    LResultadoA := LThreadA.Resultado;
    LResultadoB := LThreadB.Resultado;

    // Conta quantas reservas foram efetivadas.
    LTotalReservas :=
      Ord(LResultadoA.Sucesso) +
      Ord(LResultadoB.Sucesso);

    ShowMessage(
      'RESULTADO DO TESTE DE CONCORRÊNCIA' +
      sLineBreak +
      sLineBreak +
      'Thread A: ' + LResultadoA.Mensagem +
      sLineBreak +
      'Thread B: ' + LResultadoB.Mensagem +
      sLineBreak +
      sLineBreak +
      'Reservas realizadas: ' +
      IntToStr(LTotalReservas)
    );

  finally
    LThreadA.Free;
    LThreadB.Free;
    LEventoInicio.Free;
    LParams.Free;
  end;
end;

end.
