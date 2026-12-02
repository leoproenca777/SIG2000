unit uFrmPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  System.JSON, System.SyncObjs, System.UITypes,
  uDM, uImportacaoService, uTesteConcorrencia, Vcl.Menus,
  FireDAC.Comp.Client, FireDAC.Stan.Param;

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
  LImportacaoA: TThreadImportacao;
  LImportacaoB: TThreadImportacao;
  LResultadoA: TResultadoReserva;
  LResultadoB: TResultadoReserva;
  LResultadoImportacaoA: TResultadoImportacao;
  LResultadoImportacaoB: TResultadoImportacao;
  LCarrinhoID: Integer;
  LTexto: string;
  LQuery: TFDQuery;
  LTotalPedidos: Integer;
begin
  if MessageDlg(
    'SIM = CA12 - Reserva simultânea de estoque' +
    sLineBreak +
    'NÃO = CA13 - Importação simultânea do mesmo pedido',
    mtConfirmation,
    [mbYes, mbNo, mbCancel],
    0
  ) = mrCancel then
    Exit;

  LParams := TStringList.Create;
  LEventoInicio := TEvent.Create(nil, True, False, '');

  LThreadA := nil;
  LThreadB := nil;
  LImportacaoA := nil;
  LImportacaoB := nil;

  try
    LParams.Assign(dmDados.FDConnection.Params);

    // CA12
    if MessageDlg(
      'Executar CA12 - Reserva de estoque?',
      mtConfirmation,
      [mbYes, mbNo],
      0
    ) = mrYes then
    begin
      LThreadA := TThreadReserva.Create(
        LParams, LEventoInicio, 2001, 4);

      LThreadB := TThreadReserva.Create(
        LParams, LEventoInicio, 2001, 4);

      LThreadA.Start;
      LThreadB.Start;
      LEventoInicio.SetEvent;

      LThreadA.WaitFor;
      LThreadB.WaitFor;

      LResultadoA := LThreadA.Resultado;
      LResultadoB := LThreadB.Resultado;

      ShowMessage(
        'RESULTADO CA12' + sLineBreak + sLineBreak +
        'Thread A: ' + LResultadoA.Mensagem + sLineBreak +
        'Thread B: ' + LResultadoB.Mensagem
      );

      Exit;
    end;

    // CA13
    LTexto := '';

    if not InputQuery(
      'Teste CA13',
      'ID de um carrinho ainda não importado:',
      LTexto
    ) then
      Exit;

    if not TryStrToInt(LTexto, LCarrinhoID) or
       (LCarrinhoID <= 0) then
    begin
      ShowMessage('Informe um ID de carrinho válido.');
      Exit;
    end;

    LImportacaoA := TThreadImportacao.Create(
      LParams, LEventoInicio, LCarrinhoID);

    LImportacaoB := TThreadImportacao.Create(
      LParams, LEventoInicio, LCarrinhoID);

    LImportacaoA.Start;
    LImportacaoB.Start;

    LEventoInicio.SetEvent;

    LImportacaoA.WaitFor;
    LImportacaoB.WaitFor;

    LResultadoImportacaoA := LImportacaoA.Resultado;
    LResultadoImportacaoB := LImportacaoB.Resultado;

    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := dmDados.FDConnection;

      LQuery.SQL.Text :=
        'SELECT COUNT(*) AS TOTAL ' +
        'FROM PEDIDO WHERE COD_PORTAL = :COD_PORTAL';

      LQuery.ParamByName('COD_PORTAL').AsInteger := LCarrinhoID;
      LQuery.Open;

      LTotalPedidos := LQuery.FieldByName('TOTAL').AsInteger;
      LQuery.Close;

      LQuery.SQL.Text :=
        'SELECT STATUS, COUNT(*) AS TOTAL ' +
        'FROM IMPORTACAO_TENTATIVA ' +
        'WHERE COD_PEDIDO_PORTAL = :COD_PORTAL ' +
        'GROUP BY STATUS ORDER BY STATUS';

      LQuery.ParamByName('COD_PORTAL').AsInteger := LCarrinhoID;
      LQuery.Open;

      LTexto :=
        'RESULTADO CA13' + sLineBreak + sLineBreak +
        'Carrinho: ' + LCarrinhoID.ToString + sLineBreak +
        'Pedidos gravados: ' + LTotalPedidos.ToString +
        sLineBreak + sLineBreak +
        'Tentativas:' + sLineBreak;

      while not LQuery.Eof do
      begin
        LTexto := LTexto +
          LQuery.FieldByName('STATUS').AsString + ': ' +
          LQuery.FieldByName('TOTAL').AsString +
          sLineBreak;

        LQuery.Next;
      end;

      LQuery.Close;

      LTexto := LTexto + sLineBreak +
        'Thread A: ' + LResultadoImportacaoA.Mensagem +
        sLineBreak +
        'Thread B: ' + LResultadoImportacaoB.Mensagem;

      if LTotalPedidos <> 1 then
        LTexto := LTexto + sLineBreak + sLineBreak +
          'ATENÇÃO: resultado diferente do esperado.'
      else
        LTexto := LTexto + sLineBreak + sLineBreak +
          'Apenas um pedido foi gravado.';

      ShowMessage(LTexto);
    finally
      LQuery.Free;
    end;

  finally
    LImportacaoA.Free;
    LImportacaoB.Free;
    LThreadA.Free;
    LThreadB.Free;
    LEventoInicio.Free;
    LParams.Free;
  end;
end;

end.
