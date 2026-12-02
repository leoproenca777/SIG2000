unit uFrmConsultaEstoque;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Mask,
  Vcl.ExtCtrls,
  Vcl.Grids,
  Vcl.DBGrids,
  Data.DB,
  Datasnap.DBClient,
  uEstoque,
  uEstoqueRepository;

type
  TfrmConsultaEstoque = class(TForm)
    gbCabecalho: TGroupBox;
    edtCodigo: TLabeledEdit;
    edtProduto: TLabeledEdit;
    btnPesquisar: TButton;
    btnEntrada: TButton;
    btnSaida: TButton;
    btnAjustar: TButton;
    gbLista: TGroupBox;
    dbgEstoque: TDBGrid;

    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnEntradaClick(Sender: TObject);
    procedure btnSaidaClick(Sender: TObject);
    procedure btnAjustarClick(Sender: TObject);

  private
    FCDSEstoque: TClientDataSet;
    FDSestoque: TDataSource;
    FListaEstoque: TObjectList<TEstoque>;

    procedure CriarDataSet;
    procedure ConfigurarGrid;
    procedure CarregarEstoque;
    procedure PesquisarEstoque;
    procedure LimparDataSet;
    procedure AdicionarEstoqueDataset(AEstoque: TEstoque);
    procedure AdicionarListaDataset(ALista: TObjectList<TEstoque>);

    procedure AbrirMovimentacao(
      ATipo: TTipoMovimentacaoEstoque;
      AMensagem: string
    );

  public
  end;

var
  frmConsultaEstoque: TfrmConsultaEstoque;

implementation

{$R *.dfm}

uses
  uDM,
  uFrmEntradaEstoque;

procedure TfrmConsultaEstoque.FormCreate(Sender: TObject);
begin
  FCDSEstoque := nil;
  FDSestoque := nil;

  FListaEstoque := TObjectList<TEstoque>.Create(True);

  CriarDataSet;
end;

procedure TfrmConsultaEstoque.FormShow(Sender: TObject);
begin
  try
    CarregarEstoque;
  except
    on E: Exception do
      MessageDlg(
        'Erro ao carregar estoque:' +
        sLineBreak + sLineBreak +
        E.Message,
        mtError,
        [mbOK],
        0
      );
  end;
end;

procedure TfrmConsultaEstoque.FormDestroy(Sender: TObject);
begin
  if Assigned(dbgEstoque) then
    dbgEstoque.DataSource := nil;

  if Assigned(FDSestoque) then
    FDSestoque.DataSet := nil;

  FreeAndNil(FDSestoque);
  FreeAndNil(FCDSEstoque);
  FreeAndNil(FListaEstoque);
end;

procedure TfrmConsultaEstoque.CriarDataSet;
begin
  if Assigned(FCDSEstoque) then
    Exit;

  FCDSEstoque := TClientDataSet.Create(Self);

  FCDSEstoque.FieldDefs.Clear;

  FCDSEstoque.FieldDefs.Add('PRODUTO_ID', ftInteger);
  FCDSEstoque.FieldDefs.Add('COD_PORTAL', ftInteger);
  FCDSEstoque.FieldDefs.Add('DESCRICAO', ftString, 150);
  FCDSEstoque.FieldDefs.Add('QTD_FISICA', ftInteger);
  FCDSEstoque.FieldDefs.Add('QTD_RESERVADA', ftInteger);
  FCDSEstoque.FieldDefs.Add('QTD_DISPONIVEL', ftInteger);

  FCDSEstoque.CreateDataSet;

  FDSestoque := TDataSource.Create(Self);
  FDSestoque.DataSet := FCDSEstoque;

  dbgEstoque.DataSource := FDSestoque;

  ConfigurarGrid;
end;

procedure TfrmConsultaEstoque.ConfigurarGrid;
begin
  dbgEstoque.Columns.Clear;

  with dbgEstoque.Columns.Add do
  begin
    FieldName := 'COD_PORTAL';
    Title.Caption := 'Código Portal';
    Width := 90;
  end;

  with dbgEstoque.Columns.Add do
  begin
    FieldName := 'DESCRICAO';
    Title.Caption := 'Produto';
    Width := 250;
  end;

  with dbgEstoque.Columns.Add do
  begin
    FieldName := 'QTD_FISICA';
    Title.Caption := 'Estoque Físico';
    Width := 100;
  end;

  with dbgEstoque.Columns.Add do
  begin
    FieldName := 'QTD_RESERVADA';
    Title.Caption := 'Reservado';
    Width := 90;
  end;

  with dbgEstoque.Columns.Add do
  begin
    FieldName := 'QTD_DISPONIVEL';
    Title.Caption := 'Disponível';
    Width := 100;
  end;
end;

procedure TfrmConsultaEstoque.LimparDataSet;
begin
  if Assigned(FCDSEstoque) and FCDSEstoque.Active then
    FCDSEstoque.EmptyDataSet;
end;

procedure TfrmConsultaEstoque.AdicionarEstoqueDataset(
  AEstoque: TEstoque);
begin
  if not Assigned(AEstoque) then
    Exit;

  if not Assigned(FCDSEstoque) then
    raise Exception.Create(
      'Dataset de estoque não foi inicializado.'
    );

  FCDSEstoque.Append;

  FCDSEstoque.FieldByName('PRODUTO_ID').AsInteger :=
    AEstoque.ProdutoID;

  FCDSEstoque.FieldByName('COD_PORTAL').AsInteger :=
    AEstoque.CodigoPortal;

  FCDSEstoque.FieldByName('DESCRICAO').AsString :=
    AEstoque.Descricao;

  FCDSEstoque.FieldByName('QTD_FISICA').AsInteger :=
    AEstoque.QtdFisica;

  FCDSEstoque.FieldByName('QTD_RESERVADA').AsInteger :=
    AEstoque.QtdReservada;

  FCDSEstoque.FieldByName('QTD_DISPONIVEL').AsInteger :=
    AEstoque.QtdDisponivel;

  FCDSEstoque.Post;
end;

procedure TfrmConsultaEstoque.AdicionarListaDataset(
  ALista: TObjectList<TEstoque>);
var
  Item: TEstoque;
begin
  if not Assigned(ALista) then
    Exit;

  if not Assigned(FCDSEstoque) then
    raise Exception.Create(
      'Dataset de estoque não foi inicializado.'
    );

  FCDSEstoque.DisableControls;
  try
    LimparDataSet;

    for Item in ALista do
      AdicionarEstoqueDataset(Item);

  finally
    FCDSEstoque.EnableControls;
  end;
end;

procedure TfrmConsultaEstoque.CarregarEstoque;
var
  RepositoryEstoque: TEstoqueRepository;
  Lista: TObjectList<TEstoque>;
begin
  RepositoryEstoque := TEstoqueRepository.Create(
    dmDados.FDConnection
  );

  Lista := nil;

  try
    Lista := RepositoryEstoque.ListarTodos;

    FreeAndNil(FListaEstoque);

    FListaEstoque := Lista;
    Lista := nil;

    AdicionarListaDataset(FListaEstoque);

  finally
    Lista.Free;
    RepositoryEstoque.Free;
  end;
end;

procedure TfrmConsultaEstoque.AbrirMovimentacao(
  ATipo: TTipoMovimentacaoEstoque;
  AMensagem: string);
var
  ProdutoID: Integer;
  ProdutoSelecionado: TEstoque;
  Item: TEstoque;
  FrmMovimentacao: TfrmEntradaEstoque;
begin
  if not Assigned(FCDSEstoque) or FCDSEstoque.IsEmpty then
  begin
    MessageDlg(
      AMensagem,
      mtWarning,
      [mbOK],
      0
    );
    Exit;
  end;

  ProdutoID :=
    FCDSEstoque.FieldByName('PRODUTO_ID').AsInteger;

  ProdutoSelecionado := nil;

  for Item in FListaEstoque do
  begin
    if Item.ProdutoID = ProdutoID then
    begin
      ProdutoSelecionado := Item;
      Break;
    end;
  end;

  if not Assigned(ProdutoSelecionado) then
  begin
    MessageDlg(
      'Não foi possível localizar os dados do produto selecionado.',
      mtError,
      [mbOK],
      0
    );
    Exit;
  end;

  FrmMovimentacao := TfrmEntradaEstoque.Create(Self);
  try
    FrmMovimentacao.ConfigurarMovimentacao(ATipo);
    FrmMovimentacao.CarregarProduto(ProdutoSelecionado);

    if FrmMovimentacao.ShowModal = mrOk then
      CarregarEstoque;

  finally
    FrmMovimentacao.Free;
  end;
end;

procedure TfrmConsultaEstoque.btnEntradaClick(Sender: TObject);
begin
  AbrirMovimentacao(
    tmeEntrada,
    'Selecione um produto para registrar a entrada.'
  );
end;

procedure TfrmConsultaEstoque.btnSaidaClick(Sender: TObject);
begin
  AbrirMovimentacao(
    tmeSaida,
    'Selecione um produto para registrar a saída.'
  );
end;

procedure TfrmConsultaEstoque.btnAjustarClick(Sender: TObject);
begin
  AbrirMovimentacao(
    tmeAjuste,
    'Selecione um produto para realizar o ajuste.'
  );
end;

procedure TfrmConsultaEstoque.btnPesquisarClick(Sender: TObject);
begin
  try
    PesquisarEstoque;
  except
    on E: Exception do
      MessageDlg(
        'Erro ao pesquisar estoque:' +
        sLineBreak + sLineBreak +
        E.Message,
        mtError,
        [mbOK],
        0
      );
  end;
end;

procedure TfrmConsultaEstoque.PesquisarEstoque;
var
  Item: TEstoque;
  Codigo: Integer;
  DescricaoFiltro: string;
  ListaFiltrada: TObjectList<TEstoque>;
begin
  if not Assigned(FCDSEstoque) then
    Exit;

  if not Assigned(FListaEstoque) then
    Exit;

  Codigo := 0;

  if Trim(edtCodigo.Text) <> '' then
  begin
    if not TryStrToInt(Trim(edtCodigo.Text), Codigo) then
    begin
      MessageDlg(
        'Informe um código de portal válido.',
        mtWarning,
        [mbOK],
        0
      );

      edtCodigo.SetFocus;
      Exit;
    end;
  end;

  DescricaoFiltro := Trim(edtProduto.Text);

  ListaFiltrada := TObjectList<TEstoque>.Create(False);
  try
    for Item in FListaEstoque do
    begin
      if (Codigo > 0) and
         (Item.CodigoPortal <> Codigo) then
        Continue;

      if (DescricaoFiltro <> '') and
         (Pos(
           UpperCase(DescricaoFiltro),
           UpperCase(Item.Descricao)
         ) = 0) then
        Continue;

      ListaFiltrada.Add(Item);
    end;

    AdicionarListaDataset(ListaFiltrada);

  finally
    ListaFiltrada.Free;
  end;
end;

end.
