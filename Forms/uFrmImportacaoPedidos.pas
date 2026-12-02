unit uFrmImportacaoPedidos;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.JSON,
  System.Variants,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.Mask,
  Vcl.ExtCtrls,
  Data.DB,
  Vcl.Grids,
  Vcl.DBGrids,
  FireDAC.Comp.Client,
  uImportacaoRepository,
  uImportacaoService,
  System.UITypes;

type
  TFrmImportacaoPedidos = class(TForm)
    gbImportacao: TGroupBox;
    LabeledEdit1: TLabeledEdit;
    btnImportar: TButton;
    gbHistorico: TGroupBox;
    dbgHistorico: TDBGrid;
    btnAtualizar: TButton;
    btnReprocessar: TButton;
    dsHistorico: TDataSource;
    Button1: TButton;

    procedure btnImportarClick(Sender: TObject);
    procedure btnReprocessarClick(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);

  private
    FQueryHistorico: TFDQuery;
    FRepository: TImportacaoRepository;

    procedure AtualizarHistorico;

    function BuscarUltimaTentativaID(
      ACodigoPedido: Integer
    ): Integer;

    procedure ExecutarImportacao(
      ACodigoPedido: Integer;
      ATentativaOrigemID: Integer
    );

    procedure ExecutarSimulacaoHTTP(
      ACodigoPedido: Integer;
      AStatusHTTP: Integer
    );

    procedure ConfigurarGrid;

  public
  end;

var
  FrmImportacaoPedidos: TFrmImportacaoPedidos;

implementation

{$R *.dfm}

uses
  uDM,
  uFrmCadastroCliente;

procedure TFrmImportacaoPedidos.FormCreate(Sender: TObject);
begin
  FRepository :=
    TImportacaoRepository.Create(dmDados.FDConnection);

  FQueryHistorico := nil;

  dsHistorico.DataSet := nil;
  dbgHistorico.DataSource := dsHistorico;

  Button1.Caption := 'Testar HTTP (404 / 503)';

  ConfigurarGrid;
  AtualizarHistorico;
end;

procedure TFrmImportacaoPedidos.ConfigurarGrid;
begin
  dbgHistorico.ReadOnly := True;

  dbgHistorico.Options := dbgHistorico.Options +
    [dgTitles, dgIndicator, dgColumnResize, dgColLines,
     dgRowLines, dgTabs, dgRowSelect];
end;

procedure TFrmImportacaoPedidos.AtualizarHistorico;
begin
  dsHistorico.DataSet := nil;

  FreeAndNil(FQueryHistorico);

  FQueryHistorico := FRepository.ConsultarHistorico;

  dsHistorico.DataSet := FQueryHistorico;

  dbgHistorico.DataSource := dsHistorico;

  btnReprocessar.Enabled :=
    not FQueryHistorico.IsEmpty;
end;

function TFrmImportacaoPedidos.BuscarUltimaTentativaID(
  ACodigoPedido: Integer
): Integer;
var
  LQuery: TFDQuery;
begin
  Result := 0;

  LQuery := FRepository.ConsultarHistorico;

  try
    LQuery.First;

    while not LQuery.Eof do
    begin
      if LQuery.FieldByName(
        'COD_PEDIDO_PORTAL'
      ).AsInteger = ACodigoPedido then
      begin
        Result := LQuery.FieldByName('ID').AsInteger;
        Exit;
      end;

      LQuery.Next;
    end;

  finally
    LQuery.Free;
  end;
end;

procedure TFrmImportacaoPedidos.ExecutarImportacao(
  ACodigoPedido: Integer;
  ATentativaOrigemID: Integer
);
var
  LService: TImportacaoService;
  LCarrinho: TJSONObject;
  LFormularioCadastro: TfrmCadastroCliente;
  LResultadoCadastro: Integer;
  LCodigoCliente: Integer;
  LIDTentativaOrigem: Integer;
begin
  LService := TImportacaoService.Create(
    dmDados.FDConnection
  );

  LCarrinho := nil;

  try
    LCarrinho := LService.ImportarCarrinho(
      ACodigoPedido,
      ATentativaOrigemID
    );

    LCodigoCliente :=
      LService.CodigoClienteNaoCadastrado;

    if LCodigoCliente > 0 then
    begin
      if MessageDlg(
        'O cliente do portal ' +
        LCodigoCliente.ToString +
        ' não está cadastrado no SIG2000.' +
        sLineBreak + sLineBreak +
        'Deseja cadastrar esse cliente agora?',
        mtConfirmation,
        [mbYes, mbNo],
        0
      ) = mrYes then
      begin
        LFormularioCadastro :=
          TfrmCadastroCliente.Create(Self);

        try
          LFormularioCadastro.PreencherCodigoPortal(
            LCodigoCliente
          );

          LResultadoCadastro :=
            LFormularioCadastro.ShowModal;

        finally
          LFormularioCadastro.Free;
        end;

        if LResultadoCadastro = mrOk then
        begin
          LIDTentativaOrigem :=
            BuscarUltimaTentativaID(ACodigoPedido);

          if MessageDlg(
            'Cliente cadastrado com sucesso!' +
            sLineBreak + sLineBreak +
            'Deseja tentar importar o pedido novamente?',
            mtConfirmation,
            [mbYes, mbNo],
            0
          ) = mrYes then
          begin
            FreeAndNil(LCarrinho);

            LCarrinho := LService.ImportarCarrinho(
              ACodigoPedido,
              LIDTentativaOrigem
            );
          end;
        end;
      end;
    end;

    if LCarrinho <> nil then
      LService.ExibirDadosCarrinho(LCarrinho);

  finally
    LCarrinho.Free;
    LService.Free;

    AtualizarHistorico;
  end;
end;

procedure TFrmImportacaoPedidos.ExecutarSimulacaoHTTP(
  ACodigoPedido: Integer;
  AStatusHTTP: Integer
);
var
  LService: TImportacaoService;
  LCarrinho: TJSONObject;
begin
  LService := TImportacaoService.Create(
    dmDados.FDConnection
  );

  LCarrinho := nil;

  try
    LCarrinho := LService.ImportarCarrinho(
      ACodigoPedido,
      0,
      AStatusHTTP
    );
  finally
    LCarrinho.Free;
    LService.Free;

    AtualizarHistorico;
  end;
end;

procedure TFrmImportacaoPedidos.Button1Click(Sender: TObject);
var
  LCodigoPedido: Integer;
  LStatusHTTP: Integer;
  LTextoStatus: string;
begin
  if Trim(LabeledEdit1.Text) = '' then
  begin
    ShowMessage('Informe o código do pedido.');
    LabeledEdit1.SetFocus;
    Exit;
  end;

  if not TryStrToInt(
    Trim(LabeledEdit1.Text),
    LCodigoPedido
  ) then
  begin
    ShowMessage('Informe um número de pedido válido.');
    LabeledEdit1.SetFocus;
    Exit;
  end;

  if LCodigoPedido <= 0 then
  begin
    ShowMessage(
      'O código do pedido deve ser maior que zero.'
    );
    LabeledEdit1.SetFocus;
    Exit;
  end;

  LTextoStatus := InputBox(
    'Simulação de erro HTTP',
    'Informe o código HTTP que deseja simular (404 ou 503):',
    '404'
  );

  if Trim(LTextoStatus) = '' then
    Exit;

  if not TryStrToInt(
    Trim(LTextoStatus),
    LStatusHTTP
  ) then
  begin
    ShowMessage('Informe um código HTTP válido.');
    Exit;
  end;

  if (LStatusHTTP <> 404) and
     (LStatusHTTP <> 503) then
  begin
    ShowMessage(
      'Esta simulação aceita somente HTTP 404 ou HTTP 503.'
    );
    Exit;
  end;

  if MessageDlg(
    'Confirma a simulação de HTTP ' +
    LStatusHTTP.ToString +
    ' para o pedido ' +
    LCodigoPedido.ToString + '?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  ExecutarSimulacaoHTTP(
    LCodigoPedido,
    LStatusHTTP
  );
end;

procedure TFrmImportacaoPedidos.btnImportarClick(
  Sender: TObject
);
var
  LCodigoPedido: Integer;
begin
  if Trim(LabeledEdit1.Text) = '' then
  begin
    ShowMessage('Informe o código do pedido.');
    LabeledEdit1.SetFocus;
    Exit;
  end;

  if not TryStrToInt(
    Trim(LabeledEdit1.Text),
    LCodigoPedido
  ) then
  begin
    ShowMessage('Informe um número de pedido válido.');
    LabeledEdit1.SetFocus;
    Exit;
  end;

  if LCodigoPedido <= 0 then
  begin
    ShowMessage(
      'O código do pedido deve ser maior que zero.'
    );
    LabeledEdit1.SetFocus;
    Exit;
  end;

  ExecutarImportacao(LCodigoPedido, 0);
end;

procedure TFrmImportacaoPedidos.btnAtualizarClick(
  Sender: TObject
);
begin
  AtualizarHistorico;
end;

procedure TFrmImportacaoPedidos.btnReprocessarClick(
  Sender: TObject
);
var
  LIDTentativa: Integer;
  LCodigoPedido: Integer;
  LStatus: string;
begin
  if (FQueryHistorico = nil) or
     (not FQueryHistorico.Active) or
     FQueryHistorico.IsEmpty then
  begin
    ShowMessage(
      'Não existem tentativas para reprocessar.'
    );
    Exit;
  end;

  LIDTentativa :=
    FQueryHistorico.FieldByName('ID').AsInteger;

  LCodigoPedido :=
    FQueryHistorico.FieldByName(
      'COD_PEDIDO_PORTAL'
    ).AsInteger;

  LStatus :=
    FQueryHistorico.FieldByName('STATUS').AsString;

  if (LStatus = 'IMPORTADO') or
     (LStatus = 'JA_IMPORTADO') or
     (LStatus = 'EM_ANDAMENTO') then
  begin
    ShowMessage(
      'Esta tentativa não pode ser reprocessada.' +
      sLineBreak + sLineBreak +
      'Status atual: ' + LStatus
    );
    Exit;
  end;

  if MessageDlg(
    'Deseja tentar importar novamente o pedido ' +
    LCodigoPedido.ToString + '?' +
    sLineBreak + sLineBreak +
    'A nova tentativa será vinculada à tentativa selecionada.',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  ExecutarImportacao(
    LCodigoPedido,
    LIDTentativa
  );
end;

procedure TFrmImportacaoPedidos.FormDestroy(Sender: TObject);
begin
  dsHistorico.DataSet := nil;

  FreeAndNil(FQueryHistorico);
  FreeAndNil(FRepository);
end;

end.
