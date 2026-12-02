unit uFrmConsultaClientes;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.UITypes, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Mask, Vcl.ExtCtrls,
  Data.DB, Vcl.Grids, Vcl.DBGrids,
  FireDAC.Comp.Client, uClienteRepository;

type
  TfrmConsultaClientes = class(TForm)
    pnDetalhe: TPanel;
    gbCabecalho: TGroupBox;
    edtCodigo: TLabeledEdit;
    edtCliente: TLabeledEdit;
    btnPesquisar: TButton;
    btnCadastrar: TButton;
    btnEditar: TButton;
    btnExcluir: TButton;
    gbDetalhe: TGroupBox;
    dbgClientes: TDBGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnCadastrarClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  private
    FRepository: TClienteRepository;
    FQuery: TFDQuery;
    FDataSource: TDataSource;

    procedure PesquisarClientes;
    procedure AtualizarConsulta;
    function ClienteSelecionadoID: Integer;
  end;

var
  frmConsultaClientes: TfrmConsultaClientes;

implementation

{$R *.dfm}

uses
  uDM,
  uFrmCadastroCliente;

procedure TfrmConsultaClientes.FormCreate(Sender: TObject);
begin
  FQuery := nil;
  FRepository := nil;

  FDataSource := TDataSource.Create(Self);
  dbgClientes.DataSource := FDataSource;

  FRepository := TClienteRepository.Create(dmDados.FDConnection);

  PesquisarClientes;
end;

procedure TfrmConsultaClientes.FormDestroy(Sender: TObject);
begin
  dbgClientes.DataSource := nil;
  FDataSource.DataSet := nil;

  FreeAndNil(FQuery);
  FreeAndNil(FRepository);
end;

procedure TfrmConsultaClientes.btnPesquisarClick(Sender: TObject);
begin
  PesquisarClientes;
end;

function TfrmConsultaClientes.ClienteSelecionadoID: Integer;
begin
  Result := 0;

  if (FQuery = nil) or FQuery.IsEmpty then
    Exit;

  Result := FQuery.FieldByName('ID').AsInteger;
end;

procedure TfrmConsultaClientes.PesquisarClientes;
var
  Codigo: Integer;
  QueryNova: TFDQuery;
begin
  Codigo := 0;

  if Trim(edtCodigo.Text) <> '' then
  begin
    if not TryStrToInt(Trim(edtCodigo.Text), Codigo) then
    begin
      ShowMessage('Informe um código numérico válido.');
      edtCodigo.SetFocus;
      Exit;
    end;
  end;

  QueryNova := nil;

  try
    QueryNova := FRepository.ListarClientes(
      Codigo,
      Trim(edtCliente.Text)
    );

    if FQuery = nil then
    begin
      FQuery := QueryNova;
      QueryNova := nil;

      FDataSource.DataSet := FQuery;
    end
    else
    begin
      FDataSource.DataSet := nil;

      FQuery.Free;
      FQuery := QueryNova;
      QueryNova := nil;

      FDataSource.DataSet := FQuery;
    end;

  except
    on E: Exception do
    begin
      FreeAndNil(QueryNova);

      ShowMessage(
        'Erro ao consultar clientes:' + sLineBreak +
        E.Message
      );
    end;
  end;
end;

procedure TfrmConsultaClientes.AtualizarConsulta;
begin
  if (FQuery = nil) then
  begin
    PesquisarClientes;
    Exit;
  end;

  try
    FQuery.DisableControls;
    try
      FQuery.Close;
      FQuery.Open;
    finally
      FQuery.EnableControls;
    end;
  except
    on E: Exception do
      ShowMessage(
        'Erro ao atualizar a lista de clientes:' + sLineBreak +
        E.Message
      );
  end;
end;

procedure TfrmConsultaClientes.btnCadastrarClick(Sender: TObject);
var
  FormCadastro: TfrmCadastroCliente;
begin
  FormCadastro := TfrmCadastroCliente.Create(Self);
  try
    FormCadastro.ModoEdicao := False;

    if FormCadastro.ShowModal = mrOk then
      AtualizarConsulta;
  finally
    FormCadastro.Free;
  end;
end;

procedure TfrmConsultaClientes.btnEditarClick(Sender: TObject);
var
  FormCadastro: TfrmCadastroCliente;
  ID: Integer;
  CodigoPortal: Integer;
  Nome: string;
begin
  ID := ClienteSelecionadoID;

  if ID = 0 then
  begin
    ShowMessage('Selecione um cliente para editar.');
    Exit;
  end;

  CodigoPortal := FQuery.FieldByName('COD_PORTAL').AsInteger;
  Nome := FQuery.FieldByName('NOME').AsString;

  FormCadastro := TfrmCadastroCliente.Create(Self);
  try
    FormCadastro.CarregarCliente(ID, CodigoPortal, Nome);

    if FormCadastro.ShowModal = mrOk then
      AtualizarConsulta;
  finally
    FormCadastro.Free;
  end;
end;

procedure TfrmConsultaClientes.btnExcluirClick(Sender: TObject);
var
  ID: Integer;
  Nome: string;
begin
  ID := ClienteSelecionadoID;

  if ID = 0 then
  begin
    ShowMessage('Selecione um cliente para excluir.');
    Exit;
  end;

  Nome := FQuery.FieldByName('NOME').AsString;

  if MessageDlg(
    'Deseja realmente excluir o cliente "' + Nome + '"?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  try
    FRepository.ExcluirCliente(ID);

    ShowMessage('Cliente excluído com sucesso.');

    AtualizarConsulta;
  except
    on E: Exception do
      ShowMessage('Erro ao excluir cliente: ' + E.Message);
  end;
end;

end.
