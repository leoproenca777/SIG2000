unit uFrmConsultaPedidos;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Data.DB, Vcl.StdCtrls, Vcl.Mask, Vcl.Grids,
  Vcl.DBGrids, FireDAC.Comp.Client, uPedidoRepository;

type
  TfrmConsultaPedidos = class(TForm)
    dsPedidos: TDataSource;
    dsItens: TDataSource;
    gbCabecalho: TGroupBox;
    edtPedido: TLabeledEdit;
    edtCliente: TLabeledEdit;
    btnPesquisar: TButton;
    gbPedidos: TGroupBox;
    dbgPedidos: TDBGrid;
    gbItens: TGroupBox;
    dbgItens: TDBGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
  private
    FQueryPedidos: TFDQuery;
    FRepository: TPedidoRepository;
    FQueryItens: TFDQuery;

    procedure CarregarItensPedido(Sender: TDataSet);
  public
  end;

var
  frmConsultaPedidos: TfrmConsultaPedidos;

implementation

{$R *.dfm}

uses
  uDM;

procedure TfrmConsultaPedidos.FormCreate(Sender: TObject);
begin
  FRepository := TPedidoRepository.Create(dmDados.FDConnection);

  // Limpa o grid antes de mostrar
  FQueryItens := nil;

  // Carrega todos os pedidos na tela
  FQueryPedidos := FRepository.ConsultarPedidos('', '');

  FQueryPedidos.AfterScroll := CarregarItensPedido;

  dsPedidos.DataSet := FQueryPedidos;
  dbgPedidos.DataSource := dsPedidos;

  dsItens.DataSet := nil;
  dbgItens.DataSource := dsItens;

  // Carrega os itens do primeiro pedido
  CarregarItensPedido(FQueryPedidos);
end;

procedure TfrmConsultaPedidos.btnPesquisarClick(Sender: TObject);
begin
  // Desvincula o evento da consulta antiga
  FQueryPedidos.AfterScroll := nil;

  // Desvincula o DataSource antes de liberar a consulta
  dsPedidos.DataSet := nil;

  FQueryPedidos.Free;
  FQueryPedidos := nil;

  // Executa a nova consulta
  FQueryPedidos := FRepository.ConsultarPedidos(
    edtPedido.Text,
    edtCliente.Text
  );

  // Vincula novamente o evento
  FQueryPedidos.AfterScroll := CarregarItensPedido;

  // Vincula a nova consulta ao grid
  dsPedidos.DataSet := FQueryPedidos;
  dbgPedidos.DataSource := dsPedidos;

  // Carrega os itens do pedido atual
  CarregarItensPedido(FQueryPedidos);
end;

procedure TfrmConsultaPedidos.CarregarItensPedido(Sender: TDataSet);
var
  PedidoID: Integer;
begin
  // Verifica se a consulta existe e está ativa
  if (FQueryPedidos = nil) or
     (not FQueryPedidos.Active) then
    Exit;

  // Desvincula e libera a consulta de itens anterior
  dsItens.DataSet := nil;

  if FQueryItens <> nil then
  begin
    FQueryItens.Free;
    FQueryItens := nil;
  end;

  // Se não houver pedidos, limpa o grid de itens
  if FQueryPedidos.IsEmpty then
    Exit;

  // Obtém o ID do pedido atual
  PedidoID := FQueryPedidos.FieldByName('ID').AsInteger;

  // Consulta os itens do pedido
  FQueryItens := FRepository.ConsultarItensPedido(PedidoID);

  // Vincula os itens ao grid inferior
  dsItens.DataSet := FQueryItens;
  dbgItens.DataSource := dsItens;
end;

procedure TfrmConsultaPedidos.FormDestroy(Sender: TObject);
begin
  // Desvincula os eventos antes de liberar as consultas
  if FQueryPedidos <> nil then
    FQueryPedidos.AfterScroll := nil;

  dsPedidos.DataSet := nil;
  dsItens.DataSet := nil;

  FQueryItens.Free;
  FQueryPedidos.Free;
  FRepository.Free;
end;

end.
