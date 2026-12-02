unit uFrmHistoricoEstoque;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Mask,
  Data.DB,
  Vcl.Grids,
  Vcl.DBGrids,
  Datasnap.DBClient,
  uMovimentacaoEstoque,
  uMovimentacaoEstoqueRepository;

type
  TfrmHistoricoEstoque = class(TForm)
    gbProduto: TGroupBox;
    edtCodigo: TLabeledEdit;
    edtDescricao: TLabeledEdit;
    cmbTipo: TComboBox;
    lblTipo: TLabel;
    btnPesquisar: TButton;
    gbMovimento: TGroupBox;
    dbgMovimento: TDBGrid;
    dsHistorico: TDataSource;
    cdsHistorico: TClientDataSet;
    procedure btnPesquisarClick(Sender: TObject);
  private
    procedure InicializarFormulario;
    procedure CriarCamposDataset;
    procedure ConfigurarGrid;
    procedure CarregarHistorico;

  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  frmHistoricoEstoque: TfrmHistoricoEstoque;

implementation

{$R *.dfm}

uses
  uDM;

constructor TfrmHistoricoEstoque.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  InicializarFormulario;
end;

procedure TfrmHistoricoEstoque.InicializarFormulario;
begin
  Caption := 'Histórico de Movimentação de Estoque';
  Position := poScreenCenter;

  cmbTipo.Items.Clear;
  cmbTipo.Items.Add('Todos');
  cmbTipo.Items.Add('Entrada');
  cmbTipo.Items.Add('Saída');
  cmbTipo.Items.Add('Ajuste');

  cmbTipo.ItemIndex := 0;
  cmbTipo.Style := csDropDownList;

  CriarCamposDataset;

  dsHistorico.DataSet := cdsHistorico;
  dbgMovimento.DataSource := dsHistorico;

  ConfigurarGrid;

  btnPesquisar.OnClick := btnPesquisarClick;

  CarregarHistorico;
end;

procedure TfrmHistoricoEstoque.CriarCamposDataset;
begin
  cdsHistorico.Close;
  cdsHistorico.FieldDefs.Clear;

  cdsHistorico.FieldDefs.Add('ID', ftInteger);
  cdsHistorico.FieldDefs.Add('COD_PORTAL', ftInteger);
  cdsHistorico.FieldDefs.Add('DESCRICAO', ftString, 120);
  cdsHistorico.FieldDefs.Add('DATA_HORA', ftDateTime);
  cdsHistorico.FieldDefs.Add('TIPO', ftString, 10);
  cdsHistorico.FieldDefs.Add('QUANTIDADE', ftInteger);
  cdsHistorico.FieldDefs.Add('MOTIVO', ftString, 200);
  cdsHistorico.FieldDefs.Add('FISICO_ANTERIOR', ftInteger);
  cdsHistorico.FieldDefs.Add('FISICO_POSTERIOR', ftInteger);

  cdsHistorico.CreateDataSet;
end;

procedure TfrmHistoricoEstoque.ConfigurarGrid;
var
  Coluna: TColumn;
begin
  dbgMovimento.ReadOnly := True;

  dbgMovimento.Options :=
    dbgMovimento.Options +
    [dgTitles, dgIndicator, dgColumnResize,
     dgColLines, dgRowLines, dgTabs, dgRowSelect];

  dbgMovimento.Options :=
    dbgMovimento.Options - [dgEditing];

  dbgMovimento.Columns.Clear;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'DATA_HORA';
  Coluna.Title.Caption := 'Data/Hora';
  Coluna.Width := 140;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'COD_PORTAL';
  Coluna.Title.Caption := 'Código';
  Coluna.Width := 70;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'DESCRICAO';
  Coluna.Title.Caption := 'Produto';
  Coluna.Width := 200;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'TIPO';
  Coluna.Title.Caption := 'Tipo';
  Coluna.Width := 90;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'QUANTIDADE';
  Coluna.Title.Caption := 'Quantidade';
  Coluna.Width := 90;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'MOTIVO';
  Coluna.Title.Caption := 'Motivo';
  Coluna.Width := 260;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'FISICO_ANTERIOR';
  Coluna.Title.Caption := 'Estoque Anterior';
  Coluna.Width := 110;

  Coluna := dbgMovimento.Columns.Add;
  Coluna.FieldName := 'FISICO_POSTERIOR';
  Coluna.Title.Caption := 'Estoque Posterior';
  Coluna.Width := 120;
end;

procedure TfrmHistoricoEstoque.CarregarHistorico;
var
  Repository: TMovimentacaoEstoqueRepository;
  Lista: TObjectList<TMovimentacaoEstoque>;
  Movimentacao: TMovimentacaoEstoque;
  CodigoPortal: Integer;
  Descricao: string;
  Tipo: string;
begin
  CodigoPortal := 0;
  Descricao := Trim(edtDescricao.Text);
  Tipo := '';

  if Trim(edtCodigo.Text) <> '' then
  begin
    if not TryStrToInt(Trim(edtCodigo.Text), CodigoPortal) then
    begin
      ShowMessage('Informe um código de produto válido.');
      edtCodigo.SetFocus;
      Exit;
    end;
  end;

  case cmbTipo.ItemIndex of
    1: Tipo := 'ENTRADA';
    2: Tipo := 'SAIDA';
    3: Tipo := 'AJUSTE';
  end;

  Repository := TMovimentacaoEstoqueRepository.Create(
    dmDados.FDConnection
  );

  try
    Lista := Repository.Listar(
      CodigoPortal,
      Descricao,
      Tipo,
      Trim(edtCodigo.Text) <> ''
    );

    try
      cdsHistorico.DisableControls;
      try
        cdsHistorico.EmptyDataSet;

        for Movimentacao in Lista do
        begin
          cdsHistorico.Append;

          cdsHistorico.FieldByName('ID').AsInteger :=
            Movimentacao.ID;

          cdsHistorico.FieldByName('COD_PORTAL').AsInteger :=
            Movimentacao.CodigoPortal;

          cdsHistorico.FieldByName('DESCRICAO').AsString :=
            Movimentacao.DescricaoProduto;

          cdsHistorico.FieldByName('DATA_HORA').AsDateTime :=
            Movimentacao.DataHora;

          cdsHistorico.FieldByName('TIPO').AsString :=
            Movimentacao.Tipo;

          cdsHistorico.FieldByName('QUANTIDADE').AsInteger :=
            Movimentacao.Quantidade;

          cdsHistorico.FieldByName('MOTIVO').AsString :=
            Movimentacao.Motivo;

          cdsHistorico.FieldByName('FISICO_ANTERIOR').AsInteger :=
            Movimentacao.FisicoAnterior;

          cdsHistorico.FieldByName('FISICO_POSTERIOR').AsInteger :=
            Movimentacao.FisicoPosterior;

          cdsHistorico.Post;
        end;

        cdsHistorico.First;
      finally
        cdsHistorico.EnableControls;
      end;
    finally
      Lista.Free;
    end;
  finally
    Repository.Free;
  end;
end;

procedure TfrmHistoricoEstoque.btnPesquisarClick(Sender: TObject);
begin
  CarregarHistorico;
end;

end.
