unit uFrmCadastroProduto;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Forms,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.Dialogs,
  System.UITypes,
  uProduto,
  uProdutoRepository, Vcl.Mask, Vcl.ExtCtrls;

type
  TfrmCadastroProduto = class(TForm)
    gbProduto: TGroupBox;
    edtCodigoPortal: TLabeledEdit;
    btnSalvar: TButton;
    btnCancelar: TButton;
    edtDescricao: TLabeledEdit;

    procedure FormShow(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    FProdutoID: Integer;
    FModoEdicao: Boolean;

    procedure SalvarProduto;
    procedure LimparCampos;
  public
    procedure CarregarProduto(
      AID: Integer;
      ACodigoPortal: Integer;
      const ADescricao: string
    );

    property ProdutoID: Integer read FProdutoID;
    property ModoEdicao: Boolean read FModoEdicao;
  end;

var
  frmCadastroProduto: TfrmCadastroProduto;

implementation

{$R *.dfm}

uses
  uDM;

procedure TfrmCadastroProduto.FormShow(Sender: TObject);
begin
  if not FModoEdicao then
  begin
    LimparCampos;
    edtCodigoPortal.SetFocus;
  end;
end;

procedure TfrmCadastroProduto.LimparCampos;
begin
  FProdutoID := 0;
  FModoEdicao := False;

  edtCodigoPortal.Clear;
  edtDescricao.Clear;
end;

procedure TfrmCadastroProduto.CarregarProduto(
  AID: Integer;
  ACodigoPortal: Integer;
  const ADescricao: string);
begin
  FProdutoID := AID;
  FModoEdicao := True;

  edtCodigoPortal.Text := IntToStr(ACodigoPortal);
  edtDescricao.Text := ADescricao;
end;

procedure TfrmCadastroProduto.btnSalvarClick(Sender: TObject);
begin
  SalvarProduto;
end;

procedure TfrmCadastroProduto.SalvarProduto;
var
  CodigoPortal: Integer;
  Produto: TProduto;
  RepositoryProduto: TProdutoRepository;
begin
  if not TryStrToInt(Trim(edtCodigoPortal.Text), CodigoPortal) then
  begin
    MessageDlg(
      'Informe um código de portal válido.',
      mtWarning,
      [mbOK],
      0
    );

    edtCodigoPortal.SetFocus;
    Exit;
  end;

  if CodigoPortal <= 0 then
  begin
    MessageDlg(
      'O código do portal deve ser maior que zero.',
      mtWarning,
      [mbOK],
      0
    );

    edtCodigoPortal.SetFocus;
    Exit;
  end;

  if Trim(edtDescricao.Text).IsEmpty then
  begin
    MessageDlg(
      'Informe a descrição do produto.',
      mtWarning,
      [mbOK],
      0
    );

    edtDescricao.SetFocus;
    Exit;
  end;

  Produto := TProduto.Create(
    FProdutoID,
    CodigoPortal,
    Trim(edtDescricao.Text)
  );

  RepositoryProduto := TProdutoRepository.Create(dmDados.FDConnection);
  try
    try
      if FModoEdicao then
      begin
        RepositoryProduto.Atualizar(Produto);

        MessageDlg(
          'Produto atualizado com sucesso!',
          mtInformation,
          [mbOK],
          0
        );
      end
      else
      begin
        FProdutoID := RepositoryProduto.Inserir(Produto);

        MessageDlg(
          'Produto cadastrado com sucesso!',
          mtInformation,
          [mbOK],
          0
        );
      end;

      ModalResult := mrOk;

    except
      on E: Exception do
      begin
        MessageDlg(
          'Erro ao salvar produto:'#13#10#13 + E.Message,
          mtError,
          [mbOK],
          0
        );
      end;
    end;

  finally
    RepositoryProduto.Free;
    Produto.Free;
  end;
end;

procedure TfrmCadastroProduto.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
