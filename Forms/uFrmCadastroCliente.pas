unit uFrmCadastroCliente;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Mask;

type
  TfrmCadastroCliente = class(TForm)
    pnDetalhe: TPanel;
    edtCliente: TLabeledEdit;
    edtCodigo: TLabeledEdit;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FClienteID: Integer;
    FModoEdicao: Boolean;
    procedure SalvarCliente;
  public
    procedure CarregarCliente(AID: Integer; ACodigoPortal: Integer;
      ANome: string);

    procedure PreencherCodigoPortal(ACodigoPortal: Integer);

    property ClienteID: Integer read FClienteID;
    property ModoEdicao: Boolean read FModoEdicao write FModoEdicao;
  end;

var
  frmCadastroCliente: TfrmCadastroCliente;

implementation

{$R *.dfm}

uses
  uDM,
  uClienteRepository;

procedure TfrmCadastroCliente.FormCreate(Sender: TObject);
begin
  FClienteID := 0;
  FModoEdicao := False;

  edtCliente.MaxLength := 100;
  edtCodigo.Text := '';
  edtCliente.Text := '';
end;

procedure TfrmCadastroCliente.FormShow(Sender: TObject);
begin
  edtCliente.SetFocus;
end;

procedure TfrmCadastroCliente.CarregarCliente(
  AID: Integer;
  ACodigoPortal: Integer;
  ANome: string);
begin
  FClienteID := AID;
  FModoEdicao := True;

  edtCodigo.Text := IntToStr(ACodigoPortal);
  edtCliente.Text := ANome;

  Caption := 'Editar Cliente';
end;

procedure TfrmCadastroCliente.PreencherCodigoPortal(
  ACodigoPortal: Integer);
begin
  FClienteID := 0;
  FModoEdicao := False;

  edtCodigo.Text := IntToStr(ACodigoPortal);
  edtCliente.Clear;

  Caption := 'Cadastrar Cliente';
end;

procedure TfrmCadastroCliente.btnSalvarClick(Sender: TObject);
begin
  SalvarCliente;
end;

procedure TfrmCadastroCliente.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
  Close;
end;

procedure TfrmCadastroCliente.SalvarCliente;
var
  CodigoPortal: Integer;
  IDCliente: Integer;
  Repository: TClienteRepository;
begin
  if Trim(edtCliente.Text) = '' then
  begin
    ShowMessage('Informe o nome do cliente.');
    edtCliente.SetFocus;
    Exit;
  end;

  if not TryStrToInt(Trim(edtCodigo.Text), CodigoPortal) then
  begin
    ShowMessage('Informe um código do portal válido.');
    edtCodigo.SetFocus;
    Exit;
  end;

  if CodigoPortal <= 0 then
  begin
    ShowMessage('O código do portal deve ser maior que zero.');
    edtCodigo.SetFocus;
    Exit;
  end;

  Repository := TClienteRepository.Create(dmDados.FDConnection);
  try
    try
      if FModoEdicao then
      begin
        Repository.AtualizarCliente(
          FClienteID,
          Trim(edtCliente.Text),
          CodigoPortal
        );

        ShowMessage('Cliente atualizado com sucesso!');
      end
      else
      begin
        IDCliente := Repository.CadastrarCliente(
          Trim(edtCliente.Text),
          CodigoPortal
        );

        ShowMessage(
          'Cliente cadastrado com sucesso!' + sLineBreak +
          'Código interno: ' + IntToStr(IDCliente)
        );
      end;

      ModalResult := mrOk;

    except
      on E: Exception do
      begin
        ShowMessage('Erro ao salvar cliente: ' + E.Message);
        edtCodigo.SetFocus;
      end;
    end;
  finally
    Repository.Free;
  end;
end;

end.
