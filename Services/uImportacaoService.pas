unit uImportacaoService;

interface

uses
  System.SysUtils,
  System.JSON,
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Vcl.Dialogs,
  uAPIAuth,
  uAPICart,
  uClienteRepository,
  uProdutoRepository,
  uEstoqueRepository,
  uPedidoRepository,
  uImportacaoRepository,
  uCliente,
  uProduto;

type
  TImportacaoService = class
  private
    FConnection: TFDConnection;
    FAPIAuth: TAPIAuth;
    FAPICart: TAPICart;
    FClienteRepository: TClienteRepository;
    FProdutoRepository: TProdutoRepository;
    FEstoqueRepository: TEstoqueRepository;
    FPedidoRepository: TPedidoRepository;
    FImportacaoRepository: TImportacaoRepository;
    FIDTentativa: Integer;

    procedure FinalizarTentativa(
      AStatus: string;
      AMensagem: string
    );

    function ValidarEstoque(
      ACarrinho: TJSONObject;
      out AMensagem: string
    ): Boolean;

    function ReservarEstoqueCarrinho(
      ACarrinho: TJSONObject;
      out AMensagem: string
    ): Boolean;

  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;

    function ImportarCarrinho(ACartID: Integer): TJSONObject;
    procedure ExibirDadosCarrinho(ACarrinho: TJSONObject);

    function ValidarCliente(ACodigoPortal: Integer): Boolean;
    function ValidarProdutos(ACarrinho: TJSONObject): Boolean;
  end;

implementation

constructor TImportacaoService.Create(AConnection: TFDConnection);
begin
  inherited Create;

  FConnection := AConnection;

  FAPIAuth := TAPIAuth.Create;
  FAPICart := TAPICart.Create(FAPIAuth);

  FClienteRepository := TClienteRepository.Create(AConnection);
  FProdutoRepository := TProdutoRepository.Create(AConnection);
  FEstoqueRepository := TEstoqueRepository.Create(AConnection);
  FPedidoRepository := TPedidoRepository.Create(AConnection);
  FImportacaoRepository := TImportacaoRepository.Create(AConnection);

  FIDTentativa := 0;
end;

destructor TImportacaoService.Destroy;
begin
  FImportacaoRepository.Free;
  FPedidoRepository.Free;
  FEstoqueRepository.Free;
  FProdutoRepository.Free;
  FClienteRepository.Free;

  FAPICart.Free;
  FAPIAuth.Free;

  inherited;
end;

procedure TImportacaoService.FinalizarTentativa(
  AStatus: string;
  AMensagem: string
);
begin
  if FIDTentativa <= 0 then
    Exit;

  FImportacaoRepository.FinalizarTentativa(
    FIDTentativa,
    AStatus,
    AMensagem
  );

  FIDTentativa := 0;
end;

function TImportacaoService.ImportarCarrinho(
  ACartID: Integer
): TJSONObject;
var
  CodigoCliente: Integer;
  MensagemEstoque: string;
  MensagemReserva: string;
begin
  Result := nil;
  FIDTentativa := 0;

  // Autenticação na API
  if not FAPIAuth.Login then
    Exit;

  // Busca o carrinho na API
  Result := FAPICart.BuscarCarrinho(ACartID);

  if Result = nil then
    Exit;

  // Verifica se o pedido já foi importado
  if FPedidoRepository.PedidoJaImportado(ACartID) then
  begin
    ShowMessage(
      'O carrinho ' + ACartID.ToString +
      ' já foi importado anteriormente.'
    );
    Exit;
  end;

  // Cria o registro da tentativa
  FIDTentativa := FImportacaoRepository.CriarTentativa(ACartID);

  ShowMessage(
    'Tentativa de importação registrada. ID: ' +
    FIDTentativa.ToString
  );

  // Validação do cliente
  CodigoCliente := Result.GetValue<Integer>('userId');

  if not ValidarCliente(CodigoCliente) then
  begin
    FinalizarTentativa(
      'REJEITADO_CADASTRO',
      'Cliente portal ' + CodigoCliente.ToString +
      ' não cadastrado no SIG2000.'
    );

    ShowMessage(
      'Cliente ' + CodigoCliente.ToString +
      ' não cadastrado no SIG2000.'
    );
    Exit;
  end;

  ShowMessage(
    'Cliente ' + CodigoCliente.ToString +
    ' localizado no SIG2000.'
  );

  // Validação dos produtos
  if not ValidarProdutos(Result) then
    Exit;

  // Validação do estoque
  if not ValidarEstoque(Result, MensagemEstoque) then
  begin
    FinalizarTentativa(
      'ESTOQUE_INSUFICIENTE',
      MensagemEstoque
    );

    ShowMessage(
      'Importação rejeitada por falta de estoque.' +
      sLineBreak + sLineBreak +
      MensagemEstoque
    );
    Exit;
  end;

  ShowMessage(
    'Estoque disponível para todos os produtos do carrinho.'
  );

  // Reserva transacional de estoque
  if not ReservarEstoqueCarrinho(Result, MensagemReserva) then
  begin
    FinalizarTentativa(
      'ESTOQUE_INSUFICIENTE',
      MensagemReserva
    );

    ShowMessage(
      'Não foi possível reservar o estoque.' +
      sLineBreak + sLineBreak +
      MensagemReserva
    );
    Exit;
  end;

  ShowMessage(
    'Estoque reservado com sucesso para todos os produtos!'
  );
end;

function TImportacaoService.ValidarProdutos(
  ACarrinho: TJSONObject
): Boolean;
var
  LProdutos: TJSONArray;
  LProdutoJSON: TJSONObject;
  LProduto: TProduto;
  I: Integer;
  CodigoPortal: Integer;
  ProdutosNaoEncontrados: string;
begin
  Result := False;

  if ACarrinho = nil then
    Exit;

  LProdutos := ACarrinho.GetValue<TJSONArray>('products');

  ProdutosNaoEncontrados := '';

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProdutoJSON := LProdutos.Items[I] as TJSONObject;

    CodigoPortal := LProdutoJSON.GetValue<Integer>('id');

    LProduto := FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

    if LProduto = nil then
    begin
      ProdutosNaoEncontrados := ProdutosNaoEncontrados +
        'Produto portal ' + CodigoPortal.ToString +
        ' - ' + LProdutoJSON.GetValue<string>('title') +
        sLineBreak;
    end
    else
      LProduto.Free;
  end;

  if ProdutosNaoEncontrados <> '' then
  begin
    FinalizarTentativa(
      'REJEITADO_CADASTRO',
      'Produtos não cadastrados no SIG2000: ' +
      ProdutosNaoEncontrados
    );

    ShowMessage(
      'Importação rejeitada.' + sLineBreak +
      'Os seguintes produtos não estão cadastrados no SIG2000:' +
      sLineBreak + sLineBreak +
      ProdutosNaoEncontrados
    );
    Exit;
  end;

  Result := True;

  ShowMessage(
    'Todos os produtos do carrinho estão cadastrados no SIG2000.'
  );
end;

function TImportacaoService.ValidarEstoque(
  ACarrinho: TJSONObject;
  out AMensagem: string
): Boolean;
var
  LProdutos: TJSONArray;
  LProdutoJSON: TJSONObject;
  LProduto: TProduto;
  I: Integer;
  CodigoPortal: Integer;
  QuantidadeSolicitada: Integer;
  QuantidadeFisica: Integer;
  QuantidadeReservada: Integer;
  QuantidadeDisponivel: Integer;
begin
  Result := False;
  AMensagem := '';

  if ACarrinho = nil then
    Exit;

  LProdutos := ACarrinho.GetValue<TJSONArray>('products');

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProdutoJSON := LProdutos.Items[I] as TJSONObject;

    CodigoPortal := LProdutoJSON.GetValue<Integer>('id');
    QuantidadeSolicitada := LProdutoJSON.GetValue<Integer>('quantity');

    LProduto := FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

    if LProduto = nil then
    begin
      AMensagem := 'Produto portal ' +
        CodigoPortal.ToString +
        ' não encontrado no SIG2000.';

      Exit;
    end;

    try
      if not FEstoqueRepository.ConsultarEstoque(
        LProduto.ID,
        QuantidadeFisica,
        QuantidadeReservada
      ) then
      begin
        AMensagem := 'Estoque não localizado para o produto ' +
          LProduto.Descricao + '.';

        Exit;
      end;

      QuantidadeDisponivel :=
        QuantidadeFisica - QuantidadeReservada;

      if QuantidadeDisponivel < QuantidadeSolicitada then
      begin
        AMensagem := AMensagem +
          'Produto: ' + LProduto.Descricao + sLineBreak +
          'Código portal: ' + CodigoPortal.ToString + sLineBreak +
          'Quantidade solicitada: ' +
          QuantidadeSolicitada.ToString + sLineBreak +
          'Quantidade disponível: ' +
          QuantidadeDisponivel.ToString + sLineBreak +
          'Quantidade faltante: ' +
          (QuantidadeSolicitada - QuantidadeDisponivel).ToString +
          sLineBreak + sLineBreak;
      end;
    finally
      LProduto.Free;
    end;
  end;

  Result := AMensagem = '';
end;

function TImportacaoService.ReservarEstoqueCarrinho(
  ACarrinho: TJSONObject;
  out AMensagem: string
): Boolean;
var
  LProdutos: TJSONArray;
  LProdutoJSON: TJSONObject;
  LProduto: TProduto;
  I: Integer;
  CodigoPortal: Integer;
  QuantidadeSolicitada: Integer;
begin
  Result := False;
  AMensagem := '';

  if ACarrinho = nil then
  begin
    AMensagem := 'Carrinho inválido.';
    Exit;
  end;

  LProdutos := ACarrinho.GetValue<TJSONArray>('products');

  try
    FConnection.StartTransaction;

    for I := 0 to LProdutos.Count - 1 do
    begin
      LProdutoJSON := LProdutos.Items[I] as TJSONObject;

      CodigoPortal := LProdutoJSON.GetValue<Integer>('id');
      QuantidadeSolicitada :=
        LProdutoJSON.GetValue<Integer>('quantity');

      LProduto := FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

      if LProduto = nil then
      begin
        AMensagem :=
          'Produto portal ' + CodigoPortal.ToString +
          ' não encontrado durante a reserva.';

        FConnection.Rollback;
        Exit;
      end;

      try
        if not FEstoqueRepository.ReservarEstoque(
          LProduto.ID,
          QuantidadeSolicitada
        ) then
        begin
          AMensagem :=
            'Não foi possível reservar o produto: ' +
            LProduto.Descricao + sLineBreak +
            'Código portal: ' + CodigoPortal.ToString + sLineBreak +
            'Quantidade solicitada: ' +
            QuantidadeSolicitada.ToString + sLineBreak +
            'A reserva foi cancelada para todos os produtos.';

          FConnection.Rollback;
          Exit;
        end;
      finally
        LProduto.Free;
      end;
    end;

    // Todas as reservas foram realizadas
    FConnection.Commit;

    Result := True;

  except
    on E: Exception do
    begin
      if FConnection.InTransaction then
        FConnection.Rollback;

      AMensagem :=
        'Erro durante a reserva transacional do estoque: ' +
        E.Message;

      Result := False;
    end;
  end;
end;

procedure TImportacaoService.ExibirDadosCarrinho(
  ACarrinho: TJSONObject
);
var
  LProdutos: TJSONArray;
  LProduto: TJSONObject;
  I: Integer;
  LTexto: string;
begin
  if ACarrinho = nil then
  begin
    ShowMessage('Nenhum carrinho foi retornado pela API.');
    Exit;
  end;

  LTexto := '';

  LTexto := LTexto +
    'Carrinho: ' + ACarrinho.GetValue<Integer>('id').ToString + sLineBreak +
    'Cliente (userId): ' + ACarrinho.GetValue<Integer>('userId').ToString + sLineBreak +
    'Total bruto: ' + ACarrinho.GetValue<Double>('total').ToString + sLineBreak +
    'Total com desconto: ' + ACarrinho.GetValue<Double>('discountedTotal').ToString + sLineBreak +
    'Produtos diferentes: ' + ACarrinho.GetValue<Integer>('totalProducts').ToString + sLineBreak +
    'Quantidade total: ' + ACarrinho.GetValue<Integer>('totalQuantity').ToString + sLineBreak +
    sLineBreak;

  LProdutos := ACarrinho.GetValue<TJSONArray>('products');

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProduto := LProdutos.Items[I] as TJSONObject;

    LTexto := LTexto +
      '----------------------------------------' + sLineBreak +
      'Produto ID: ' + LProduto.GetValue<Integer>('id').ToString + sLineBreak +
      'Nome: ' + LProduto.GetValue<string>('title') + sLineBreak +
      'Preço unitário: ' + LProduto.GetValue<Double>('price').ToString + sLineBreak +
      'Quantidade: ' + LProduto.GetValue<Integer>('quantity').ToString + sLineBreak +
      'Total bruto: ' + LProduto.GetValue<Double>('total').ToString + sLineBreak +
      'Desconto: ' + LProduto.GetValue<Double>('discountPercentage').ToString + '%' + sLineBreak +
      'Total líquido: ' + LProduto.GetValue<Double>('discountedTotal').ToString + sLineBreak +
      sLineBreak;
  end;

  ShowMessage(LTexto);
end;

function TImportacaoService.ValidarCliente(
  ACodigoPortal: Integer
): Boolean;
var
  Cliente: TCliente;
begin
  Cliente := FClienteRepository.BuscarPorCodigoPortal(ACodigoPortal);

  Result := Cliente <> nil;

  Cliente.Free;
end;

end.
