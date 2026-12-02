unit uFrmConsultaProdutos;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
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
  uProduto,
  uProdutoRepository;

type
  TfrmConsultaProdutos = class(TForm)
    gbCabecalho: TGroupBox;
    edtCodigo: TLabeledEdit;
    edtProduto: TLabeledEdit;
    btnPesquisar: TButton;
    btnCadastrar: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    gbDetalhe: TGroupBox;
    dbgProdutos: TDBGrid;

    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnCadastrarClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  private
    FCDSProdutos: TClientDataSet;
    FDSProdutos: TDataSource;

    procedure CriarDataSet;
    procedure CarregarProdutos;
    procedure PesquisarProdutos;
    procedure AdicionarProdutoDataset(AProduto: TProduto);
    procedure AdicionarListaDataset(AProdutos: TObjectList<TProduto>);
    function ObterProdutoSelecionadoID: Integer;
  public
  end;

var
  frmConsultaProdutos: TfrmConsultaProdutos;

implementation

{$R *.dfm}

uses
  uDM,
  uFrmCadastroProduto;

procedure TfrmConsultaProdutos.FormCreate(Sender: TObject);
begin
  FCDSProdutos := nil;
  FDSProdutos := nil;

  CriarDataSet;
end;

procedure TfrmConsultaProdutos.FormDestroy(Sender: TObject);
begin
  if Assigned(dbgProdutos) then
    dbgProdutos.DataSource := nil;

  if Assigned(FDSProdutos) then
    FDSProdutos.DataSet := nil;

  FreeAndNil(FDSProdutos);
  FreeAndNil(FCDSProdutos);
end;

procedure TfrmConsultaProdutos.CriarDataSet;
begin
  if Assigned(FCDSProdutos) then
    Exit;

  FCDSProdutos := TClientDataSet.Create(Self);

  FCDSProdutos.FieldDefs.Clear;

  FCDSProdutos.FieldDefs.Add('ID', ftInteger);
  FCDSProdutos.FieldDefs.Add('COD_PORTAL', ftInteger);
  FCDSProdutos.FieldDefs.Add('DESCRICAO', ftString, 150);

  FCDSProdutos.CreateDataSet;

  FDSProdutos := TDataSource.Create(Self);
  FDSProdutos.DataSet := FCDSProdutos;

  dbgProdutos.DataSource := FDSProdutos;
end;

procedure TfrmConsultaProdutos.FormShow(Sender: TObject);
begin
  try
    if not Assigned(FCDSProdutos) then
      CriarDataSet;

    CarregarProdutos;

  except
    on E: Exception do
    begin
      MessageDlg(
        'Erro ao carregar produtos:'#13#10#13 + E.Message,
        mtError,
        [mbOK],
        0
      );
    end;
  end;
end;

procedure TfrmConsultaProdutos.AdicionarProdutoDataset(AProduto: TProduto);
begin
  if not Assigned(AProduto) then
    Exit;

  if not Assigned(FCDSProdutos) then
    raise Exception.Create('Dataset de produtos não foi inicializado.');

  FCDSProdutos.Append;

  FCDSProdutos.FieldByName('ID').AsInteger :=
    AProduto.ID;

  FCDSProdutos.FieldByName('COD_PORTAL').AsInteger :=
    AProduto.CodigoPortal;

  FCDSProdutos.FieldByName('DESCRICAO').AsString :=
    AProduto.Descricao;

  FCDSProdutos.Post;
end;

procedure TfrmConsultaProdutos.AdicionarListaDataset(
  AProdutos: TObjectList<TProduto>);
var
  Produto: TProduto;
begin
  if not Assigned(AProdutos) then
    Exit;

  FCDSProdutos.DisableControls;
  try
    FCDSProdutos.EmptyDataSet;

    for Produto in AProdutos do
      AdicionarProdutoDataset(Produto);

  finally
    FCDSProdutos.EnableControls;
  end;
end;

procedure TfrmConsultaProdutos.CarregarProdutos;
var
  RepositoryProduto: TProdutoRepository;
  Produtos: TObjectList<TProduto>;
begin
  if not Assigned(dmDados) then
    raise Exception.Create('DataModule de dados não foi inicializado.');

  if not Assigned(dmDados.FDConnection) then
    raise Exception.Create('Conexão com o banco não foi inicializada.');

  RepositoryProduto := TProdutoRepository.Create(dmDados.FDConnection);
  try
    Produtos := RepositoryProduto.ListarTodos;

    try
      AdicionarListaDataset(Produtos);
    finally
      Produtos.Free;
    end;

  finally
    RepositoryProduto.Free;
  end;
end;

procedure TfrmConsultaProdutos.btnPesquisarClick(Sender: TObject);
begin
  PesquisarProdutos;
end;

procedure TfrmConsultaProdutos.PesquisarProdutos;
var
  CodigoPortal: Integer;
  Produto: TProduto;
  Produtos: TObjectList<TProduto>;
  RepositoryProduto: TProdutoRepository;
begin
  if not Assigned(FCDSProdutos) then
    Exit;

  RepositoryProduto := TProdutoRepository.Create(dmDados.FDConnection);
  try
    // Pesquisa pelo código do portal

    if Trim(edtCodigo.Text) <> '' then
    begin
      if not TryStrToInt(Trim(edtCodigo.Text), CodigoPortal) then
      begin
        MessageDlg(
          'Informe um código válido.',
          mtWarning,
          [mbOK],
          0
        );

        edtCodigo.SetFocus;
        Exit;
      end;

      FCDSProdutos.EmptyDataSet;

      Produto := RepositoryProduto.BuscarPorCodigoPortal(CodigoPortal);
      try
        if Assigned(Produto) then
          AdicionarProdutoDataset(Produto);
      finally
        Produto.Free;
      end;

      Exit;
    end;

    // Pesquisa pela descrição

    if Trim(edtProduto.Text) <> '' then
    begin
      Produtos := RepositoryProduto.BuscarPorDescricao(
        Trim(edtProduto.Text)
      );

      try
        AdicionarListaDataset(Produtos);
      finally
        Produtos.Free;
      end;

      Exit;
    end;

    // Sem filtros, retorna todos os produtos

    CarregarProdutos;

  finally
    RepositoryProduto.Free;
  end;
end;

function TfrmConsultaProdutos.ObterProdutoSelecionadoID: Integer;
begin
  Result := 0;

  if not Assigned(FCDSProdutos) then
    Exit;

  if FCDSProdutos.IsEmpty then
    Exit;

  Result := FCDSProdutos.FieldByName('ID').AsInteger;
end;

procedure TfrmConsultaProdutos.btnCadastrarClick(Sender: TObject);
var
  FrmCadastro: TfrmCadastroProduto;
begin
  FrmCadastro := TfrmCadastroProduto.Create(Self);
  try
    if FrmCadastro.ShowModal = mrOk then
      CarregarProdutos;
  finally
    FrmCadastro.Free;
  end;
end;

procedure TfrmConsultaProdutos.btnEditarClick(Sender: TObject);
var
  ID: Integer;
  CodigoPortal: Integer;
  Descricao: string;
  FrmCadastro: TfrmCadastroProduto;
begin
  ID := ObterProdutoSelecionadoID;

  if ID = 0 then
  begin
    MessageDlg(
      'Selecione um produto para editar.',
      mtWarning,
      [mbOK],
      0
    );
    Exit;
  end;

  CodigoPortal := FCDSProdutos.FieldByName('COD_PORTAL').AsInteger;
  Descricao := FCDSProdutos.FieldByName('DESCRICAO').AsString;

  FrmCadastro := TfrmCadastroProduto.Create(Self);
  try
    FrmCadastro.CarregarProduto(
      ID,
      CodigoPortal,
      Descricao
    );

    if FrmCadastro.ShowModal = mrOk then
      CarregarProdutos;

  finally
    FrmCadastro.Free;
  end;
end;

procedure TfrmConsultaProdutos.btnExcluirClick(Sender: TObject);
var
  ID: Integer;
  CodigoPortal: Integer;
  Descricao: string;
  RepositoryProduto: TProdutoRepository;
begin
  ID := ObterProdutoSelecionadoID;

  if ID = 0 then
  begin
    MessageDlg(
      'Selecione um produto para excluir.',
      mtWarning,
      [mbOK],
      0
    );
    Exit;
  end;

  CodigoPortal := FCDSProdutos.FieldByName('COD_PORTAL').AsInteger;
  Descricao := FCDSProdutos.FieldByName('DESCRICAO').AsString;

  if MessageDlg(
    'Deseja realmente excluir este produto?' + sLineBreak + sLineBreak +
    'Código: ' + IntToStr(CodigoPortal) + sLineBreak +
    'Descrição: ' + Descricao,
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  RepositoryProduto := TProdutoRepository.Create(dmDados.FDConnection);
  try
    try
      RepositoryProduto.Excluir(ID);

      MessageDlg(
        'Produto excluído com sucesso!',
        mtInformation,
        [mbOK],
        0
      );

      CarregarProdutos;

    except
      on E: Exception do
      begin
        MessageDlg(
          'Erro ao excluir produto:'#13#10#13 + E.Message,
          mtError,
          [mbOK],
          0
        );
      end;
    end;

  finally
    RepositoryProduto.Free;
  end;
end;

end.
