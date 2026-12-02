unit uFrmEntradaEstoque;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Mask,
  Vcl.ExtCtrls,
  uEstoque,
  uEstoqueRepository;

type
  TfrmEntradaEstoque = class(TForm)
    gbProduto: TGroupBox;
    edtCodigo: TLabeledEdit;
    edtDescricao: TLabeledEdit;
    gbEstoque: TGroupBox;
    edtFisico: TLabeledEdit;
    edtReservado: TLabeledEdit;
    edtDisponivel: TLabeledEdit;
    gbQuantidade: TGroupBox;
    edtQuantidade: TLabeledEdit;
    edtMotivo: TLabeledEdit;
    btnConfirmar: TButton;
    btnCancelar: TButton;

    procedure FormShow(Sender: TObject);
    procedure btnConfirmarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);

  private
    FProdutoID: Integer;
    FEstoqueFisico: Integer;
    FEstoqueReservado: Integer;
    FTipoMovimentacao: TTipoMovimentacaoEstoque;

    procedure ValidarQuantidade(out AQuantidade: Integer);
    procedure ValidarMotivo;
    procedure ExecutarMovimentacao(
      AQuantidade: Integer;
      AMotivo: string
    );
    function ObterDescricaoMovimentacao: string;

  public
    procedure ConfigurarMovimentacao(
      ATipo: TTipoMovimentacaoEstoque
    );

    procedure CarregarProduto(AEstoque: TEstoque);
  end;

var
  frmEntradaEstoque: TfrmEntradaEstoque;

implementation

{$R *.dfm}

uses
  uDM;

procedure TfrmEntradaEstoque.ConfigurarMovimentacao(
  ATipo: TTipoMovimentacaoEstoque);
begin
  FTipoMovimentacao := ATipo;

  case FTipoMovimentacao of

    tmeEntrada:
    begin
      Caption := 'Entrada de Estoque';
      gbQuantidade.Caption := 'Quantidade a adicionar';
      btnConfirmar.Caption := 'Confirmar Entrada';
      edtQuantidade.EditLabel.Caption := '> 0';
    end;

    tmeSaida:
    begin
      Caption := 'Saída de Estoque';
      gbQuantidade.Caption := 'Quantidade a retirar';
      btnConfirmar.Caption := 'Confirmar Saída';
      edtQuantidade.EditLabel.Caption := '> 0';
    end;

    tmeAjuste:
    begin
      Caption := 'Ajuste de Estoque';
      gbQuantidade.Caption := 'Novo estoque físico';
      btnConfirmar.Caption := 'Confirmar Ajuste';
      edtQuantidade.EditLabel.Caption := '>= 0';
    end;

  end;

  edtMotivo.EditLabel.Caption := 'Motivo da movimentação';
end;

procedure TfrmEntradaEstoque.FormShow(Sender: TObject);
begin
  edtQuantidade.Clear;
  edtMotivo.Clear;

  edtMotivo.MaxLength := 200;

  edtQuantidade.SetFocus;
end;

procedure TfrmEntradaEstoque.CarregarProduto(
  AEstoque: TEstoque);
begin
  if not Assigned(AEstoque) then
    raise Exception.Create('Estoque não informado.');

  FProdutoID := AEstoque.ProdutoID;
  FEstoqueFisico := AEstoque.QtdFisica;
  FEstoqueReservado := AEstoque.QtdReservada;

  edtCodigo.Text := IntToStr(AEstoque.CodigoPortal);
  edtDescricao.Text := AEstoque.Descricao;
  edtFisico.Text := IntToStr(AEstoque.QtdFisica);
  edtReservado.Text := IntToStr(AEstoque.QtdReservada);
  edtDisponivel.Text := IntToStr(AEstoque.QtdDisponivel);

  edtCodigo.ReadOnly := True;
  edtDescricao.ReadOnly := True;
  edtFisico.ReadOnly := True;
  edtReservado.ReadOnly := True;
  edtDisponivel.ReadOnly := True;

  edtMotivo.MaxLength := 200;
end;

function TfrmEntradaEstoque.ObterDescricaoMovimentacao: string;
begin
  case FTipoMovimentacao of

    tmeEntrada:
      Result := 'entrada';

    tmeSaida:
      Result := 'saída';

    tmeAjuste:
      Result := 'ajuste';

  else
    Result := 'movimentação';
  end;
end;

procedure TfrmEntradaEstoque.ValidarMotivo;
begin
  if Trim(edtMotivo.Text) = '' then
    raise Exception.Create(
      'Informe o motivo da movimentação.'
    );

  if Length(Trim(edtMotivo.Text)) > 200 then
    raise Exception.Create(
      'O motivo deve possuir no máximo 200 caracteres.'
    );
end;

procedure TfrmEntradaEstoque.ValidarQuantidade(
  out AQuantidade: Integer);
begin
  if not TryStrToInt(
    Trim(edtQuantidade.Text),
    AQuantidade
  ) then
    raise Exception.Create(
      'Informe uma quantidade inteira válida.'
    );

  case FTipoMovimentacao of

    tmeEntrada,
    tmeSaida:
    begin
      if AQuantidade <= 0 then
        raise Exception.Create(
          'A quantidade deve ser maior que zero.'
        );
    end;

    tmeAjuste:
    begin
      if AQuantidade < 0 then
        raise Exception.Create(
          'O novo estoque não pode ser negativo.'
        );

      if AQuantidade < FEstoqueReservado then
        raise Exception.Create(
          'O novo estoque não pode ser inferior ' +
          'à quantidade reservada (' +
          IntToStr(FEstoqueReservado) + ').'
        );
    end;

  end;
end;

procedure TfrmEntradaEstoque.ExecutarMovimentacao(
  AQuantidade: Integer;
  AMotivo: string);
var
  RepositoryEstoque: TEstoqueRepository;
begin
  RepositoryEstoque := TEstoqueRepository.Create(
    dmDados.FDConnection
  );

  try
    case FTipoMovimentacao of

      tmeEntrada:
        RepositoryEstoque.EntradaEstoque(
          FProdutoID,
          AQuantidade,
          AMotivo
        );

      tmeSaida:
        RepositoryEstoque.SaidaEstoque(
          FProdutoID,
          AQuantidade,
          AMotivo
        );

      tmeAjuste:
        RepositoryEstoque.AjustarEstoque(
          FProdutoID,
          AQuantidade,
          AMotivo
        );

    end;

  finally
    RepositoryEstoque.Free;
  end;
end;

procedure TfrmEntradaEstoque.btnConfirmarClick(Sender: TObject);
var
  Quantidade: Integer;
  Motivo: string;
  MensagemConfirmacao: string;
  MensagemSucesso: string;
begin
  try
    if FProdutoID <= 0 then
      raise Exception.Create(
        'Nenhum produto foi selecionado.'
      );

    ValidarQuantidade(Quantidade);
    ValidarMotivo;

    Motivo := Trim(edtMotivo.Text);

    case FTipoMovimentacao of

      tmeEntrada:
        MensagemConfirmacao :=
          'Confirma a entrada de ' +
          IntToStr(Quantidade) +
          ' unidade(s) para o produto ' +
          edtDescricao.Text + '?' +
          sLineBreak + sLineBreak +
          'Motivo: ' + Motivo;

      tmeSaida:
        MensagemConfirmacao :=
          'Confirma a saída de ' +
          IntToStr(Quantidade) +
          ' unidade(s) do produto ' +
          edtDescricao.Text + '?' +
          sLineBreak + sLineBreak +
          'Motivo: ' + Motivo;

      tmeAjuste:
        MensagemConfirmacao :=
          'Confirma o ajuste do estoque físico do produto ' +
          edtDescricao.Text + ' para ' +
          IntToStr(Quantidade) + ' unidade(s)?' +
          sLineBreak + sLineBreak +
          'Motivo: ' + Motivo;

    end;

    if MessageDlg(
      MensagemConfirmacao,
      mtConfirmation,
      [mbYes, mbNo],
      0
    ) <> mrYes then
      Exit;

    ExecutarMovimentacao(
      Quantidade,
      Motivo
    );

    case FTipoMovimentacao of

      tmeEntrada:
        MensagemSucesso :=
          'Entrada registrada com sucesso!' +
          sLineBreak + sLineBreak +
          'Quantidade adicionada: ' +
          IntToStr(Quantidade) +
          sLineBreak +
          'Motivo: ' + Motivo;

      tmeSaida:
        MensagemSucesso :=
          'Saída registrada com sucesso!' +
          sLineBreak + sLineBreak +
          'Quantidade retirada: ' +
          IntToStr(Quantidade) +
          sLineBreak +
          'Motivo: ' + Motivo;

      tmeAjuste:
        MensagemSucesso :=
          'Estoque ajustado com sucesso!' +
          sLineBreak + sLineBreak +
          'Novo estoque físico: ' +
          IntToStr(Quantidade) +
          sLineBreak +
          'Motivo: ' + Motivo;

    end;

    MessageDlg(
      MensagemSucesso,
      mtInformation,
      [mbOK],
      0
    );

    ModalResult := mrOk;

  except
    on E: Exception do
      MessageDlg(
        'Erro ao realizar ' +
        ObterDescricaoMovimentacao + ':' +
        sLineBreak + sLineBreak +
        E.Message,
        mtError,
        [mbOK],
        0
      );
  end;
end;

procedure TfrmEntradaEstoque.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.
