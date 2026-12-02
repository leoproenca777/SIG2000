unit uImportacaoService;

interface

uses
  System.SysUtils,
  System.JSON,
  System.UITypes,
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
  uProduto,
  uPedido,
  uPedidoItem,
  System.Generics.Collections;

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

    FCodigoClienteNaoCadastrado: Integer;
    FCodigoClienteTeste999: Integer;

    function GerarCarrinhoTeste999: TJSONObject;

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

    function MontarPedido(
      ACarrinho: TJSONObject
    ): TPedido;

  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;

    function ImportarCarrinho(
      ACartID: Integer;
      ATentativaOrigemID: Integer = 0;
      AStatusHTTPSimulado: Integer = 0
    ): TJSONObject;

    procedure ExibirDadosCarrinho(ACarrinho: TJSONObject);

    function ValidarCliente(ACodigoPortal: Integer): Boolean;
    function ValidarProdutos(ACarrinho: TJSONObject): Boolean;

    property CodigoClienteNaoCadastrado: Integer
      read FCodigoClienteNaoCadastrado;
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

  FCodigoClienteNaoCadastrado := 0;

  // Código fictício persistente durante a vida deste serviço.
  // Evita gerar outro cliente quando o carrinho 999 é reimportado.
  Randomize;
  repeat
    FCodigoClienteTeste999 := 900000 + Random(100000);
  until not ValidarCliente(FCodigoClienteTeste999);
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

function TImportacaoService.GerarCarrinhoTeste999: TJSONObject;
var
  LProdutos: TJSONArray;
begin
  Result := TJSONObject.Create;
  LProdutos := TJSONArray.Create;

  // JSON de teste sem produtos: o foco é validar o cadastro do cliente.
  // A lista vazia evita depender de produtos/estoque já cadastrados.
  Result.AddPair('id', TJSONNumber.Create(999));
  Result.AddPair('userId', TJSONNumber.Create(FCodigoClienteTeste999));
  Result.AddPair('total', TJSONNumber.Create(0));
  Result.AddPair('discountedTotal', TJSONNumber.Create(0));
  Result.AddPair('totalProducts', TJSONNumber.Create(0));
  Result.AddPair('totalQuantity', TJSONNumber.Create(0));
  Result.AddPair('products', LProdutos);
end;

function TImportacaoService.ImportarCarrinho(
  ACartID: Integer;
  ATentativaOrigemID: Integer;
  AStatusHTTPSimulado: Integer
): TJSONObject;
var
  CodigoCliente: Integer;
  MensagemEstoque: string;
  MensagemReserva: string;
  MensagemErro: string;
  Pedido: TPedido;
  ReservaFalhou: Boolean;
  CarrinhoTeste: Boolean;
begin
  Result := nil;
  FIDTentativa := 0;
  Pedido := nil;
  ReservaFalhou := False;
  MensagemErro := '';
  MensagemEstoque := '';
  MensagemReserva := '';
  CarrinhoTeste := ACartID = 999;

  // Limpa o código a cada nova importação
  FCodigoClienteNaoCadastrado := 0;

  // 1. Cria o registro da tentativa antes de iniciar o processo
  try
    FIDTentativa :=
      FImportacaoRepository.CriarTentativa(
        ACartID,
        ATentativaOrigemID
      );

    // 2. Verifica se o pedido já foi importado
    if FPedidoRepository.PedidoJaImportado(ACartID) then
    begin
      FinalizarTentativa(
        'JA_IMPORTADO',
        'O carrinho já foi importado anteriormente.'
      );

      ShowMessage(
        'O carrinho ' + ACartID.ToString +
        ' já foi importado anteriormente.'
      );

      Exit;
    end;

    // 3. Autenticação: carrinho 999 é local e não usa API.
    if not CarrinhoTeste then
    begin
      try
        if not FAPIAuth.Login then
        begin
          FinalizarTentativa(
            'FALHA_AUTENTICACAO',
            'Não foi possível autenticar na API DummyJSON.'
          );

          ShowMessage(
            'Falha na autenticação da API.' +
            sLineBreak + sLineBreak +
            'Verifique as credenciais.'
          );

          Exit;
        end;
      except
        on E: Exception do
        begin
          FinalizarTentativa(
            'FALHA_AUTENTICACAO',
            'Erro durante a autenticação: ' + E.Message
          );

          ShowMessage(
            'Falha durante a autenticação.' +
            sLineBreak + sLineBreak +
            E.Message
          );

          Exit;
        end;
      end;
    end;

    // 4. Consulta o carrinho
    if CarrinhoTeste then
      Result := GerarCarrinhoTeste999
    else
      Result := FAPICart.BuscarCarrinho(
        ACartID,
        AStatusHTTPSimulado
      );

    if Result = nil then
    begin
      if FAPICart.UltimoStatusCode = 404 then
      begin
        FinalizarTentativa(
          'NAO_ENCONTRADO',
          'Pedido ' + ACartID.ToString +
          ' não encontrado no portal. HTTP 404.'
        );

        ShowMessage(
          'Pedido ' + ACartID.ToString +
          ' não encontrado no portal.' +
          sLineBreak + sLineBreak +
          'HTTP Status: 404'
        );
      end
      else
      begin
        FinalizarTentativa(
          'FALHA_API',
          'Não foi possível obter o pedido ' +
          ACartID.ToString +
          ' na API. HTTP Status: ' +
          FAPICart.UltimoStatusCode.ToString
        );

        ShowMessage(
          'Falha ao consultar o pedido ' +
          ACartID.ToString +
          ' na API.' +
          sLineBreak + sLineBreak +
          'HTTP Status: ' +
          FAPICart.UltimoStatusCode.ToString
        );
      end;

      Exit;
    end;

    // 5. Valida o cliente
    CodigoCliente :=
      Result.GetValue<Integer>('userId');

    if not ValidarCliente(CodigoCliente) then
    begin
      FCodigoClienteNaoCadastrado := CodigoCliente;

      FinalizarTentativa(
        'REJEITADO_CADASTRO',
        'Cliente portal ' + CodigoCliente.ToString +
        ' não cadastrado no SIG2000.'
      );

      ShowMessage(
        'Pedido ' + ACartID.ToString +
        ' rejeitado.' + sLineBreak + sLineBreak +
        'Cliente do portal ' + CodigoCliente.ToString +
        ' não está cadastrado no SIG2000.'
      );

      Exit;
    end;

    // 6. Valida os produtos
    if not ValidarProdutos(Result) then
      Exit;

    // 7. Valida o estoque antes da transação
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

    // 8. Monta o pedido e os itens
    try
      Pedido := MontarPedido(Result);
    except
      on E: Exception do
      begin
        FinalizarTentativa(
          'FALHA_GRAVACAO',
          E.Message
        );

        ShowMessage(
          'Erro ao montar o pedido:' +
          sLineBreak + sLineBreak +
          E.Message
        );

        Exit;
      end;
    end;

    // 9. Reserva estoque e grava pedido na mesma transação
    try
      FConnection.StartTransaction;

      try
        // Reserva estoque
        if not ReservarEstoqueCarrinho(
          Result,
          MensagemReserva
        ) then
        begin
          ReservaFalhou := True;
          raise Exception.Create(MensagemReserva);
        end;

        // Grava PEDIDO e PEDIDO_ITEM
        FPedidoRepository.GravarPedido(Pedido);

        // Confirma toda a operação
        FConnection.Commit;

      except
        on E: Exception do
        begin
          if FConnection.InTransaction then
            FConnection.Rollback;

          MensagemErro := E.Message;
        end;
      end;

    finally
      Pedido.Free;
      Pedido := nil;
    end;

    // 10. Trata erro da transação
    if MensagemErro <> '' then
    begin
      // Verifica se outra execução importou o mesmo pedido
      // enquanto esta transação estava em andamento.
      if FPedidoRepository.PedidoJaImportado(ACartID) then
      begin
        FinalizarTentativa(
          'JA_IMPORTADO',
          'O pedido já foi importado por outra execução simultânea.'
        );

        ShowMessage(
          'O pedido ' + ACartID.ToString +
          ' já foi importado por outra execução.' +
          sLineBreak + sLineBreak +
          'Nenhuma duplicidade foi gravada.'
        );

        Exit;
      end;

      if ReservaFalhou then
      begin
        FinalizarTentativa(
          'ESTOQUE_INSUFICIENTE',
          MensagemErro
        );

        ShowMessage(
          'Reserva de estoque não realizada.' +
          sLineBreak + sLineBreak +
          MensagemErro
        );
      end
      else
      begin
        FinalizarTentativa(
          'FALHA_GRAVACAO',
          MensagemErro
        );

        ShowMessage(
          'Falha na gravação do pedido.' +
          sLineBreak + sLineBreak +
          MensagemErro
        );
      end;

      Exit;
    end;

    // 11. Finaliza a importação com sucesso
    FinalizarTentativa(
      'IMPORTADO',
      'Pedido, itens e reserva de estoque gravados com sucesso.'
    );

    ShowMessage(
      'Importação realizada com sucesso!' +
      sLineBreak +
      'Pedido gravado.' +
      sLineBreak +
      'Estoque reservado.'
    );

  except
    on E: Exception do
    begin
      // Tratamento geral de qualquer exceção inesperada
      if FConnection.InTransaction then
        FConnection.Rollback;

      Pedido.Free;

      // Evita retornar um carrinho como se a importação
      // tivesse sido processada normalmente
      Result.Free;
      Result := nil;

      FinalizarTentativa(
        'FALHA_GRAVACAO',
        'Erro inesperado durante a importação: ' +
        E.Message
      );

      ShowMessage(
        'Erro inesperado durante a importação.' +
        sLineBreak + sLineBreak +
        E.Message
      );
    end;
  end;
end;

function TImportacaoService.MontarPedido(
  ACarrinho: TJSONObject
): TPedido;
var
  LProdutos: TJSONArray;
  LProdutoJSON: TJSONObject;
  LProduto: TProduto;
  LCliente: TCliente;
  LItem: TPedidoItem;
  I: Integer;
  CodigoPortal: Integer;
  Quantidade: Integer;
  Preco: Currency;
  TotalLiquidoItem: Currency;
begin
  Result := TPedido.Create;

  try
    Result.CodigoPortal :=
      ACarrinho.GetValue<Integer>('id');

    // Localiza o cliente interno
    LCliente :=
      FClienteRepository.BuscarPorCodigoPortal(
        ACarrinho.GetValue<Integer>('userId')
      );

    if LCliente = nil then
      raise Exception.Create(
        'Cliente não encontrado durante a montagem do pedido.'
      );

    try
      Result.ClienteID := LCliente.ID;
    finally
      LCliente.Free;
    end;

    Result.TotalLiquido :=
      ACarrinho.GetValue<Double>('discountedTotal');

    LProdutos :=
      ACarrinho.GetValue<TJSONArray>('products');

    // Monta os itens do pedido
    for I := 0 to LProdutos.Count - 1 do
    begin
      LProdutoJSON := LProdutos.Items[I] as TJSONObject;

      CodigoPortal :=
        LProdutoJSON.GetValue<Integer>('id');

      Quantidade :=
        LProdutoJSON.GetValue<Integer>('quantity');

      Preco :=
        LProdutoJSON.GetValue<Double>('price');

      TotalLiquidoItem :=
        LProdutoJSON.GetValue<Double>('discountedTotal');

      LProduto :=
        FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

      if LProduto = nil then
        raise Exception.Create(
          'Produto portal ' + CodigoPortal.ToString +
          ' não encontrado durante a montagem do pedido.'
        );

      try
        LItem := TPedidoItem.Create(
          I + 1,
          LProduto.ID,
          Quantidade,
          Preco,
          TotalLiquidoItem
        );

        Result.Itens.Add(LItem);
      finally
        LProduto.Free;
      end;
    end;

  except
    Result.Free;
    raise;
  end;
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

  LProdutos :=
    ACarrinho.GetValue<TJSONArray>('products');

  ProdutosNaoEncontrados := '';

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProdutoJSON := LProdutos.Items[I] as TJSONObject;

    CodigoPortal :=
      LProdutoJSON.GetValue<Integer>('id');

    LProduto :=
      FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

    if LProduto = nil then
    begin
      ProdutosNaoEncontrados :=
        ProdutosNaoEncontrados +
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

  LProdutos :=
    ACarrinho.GetValue<TJSONArray>('products');

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProdutoJSON := LProdutos.Items[I] as TJSONObject;

    CodigoPortal :=
      LProdutoJSON.GetValue<Integer>('id');

    QuantidadeSolicitada :=
      LProdutoJSON.GetValue<Integer>('quantity');

    LProduto :=
      FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

    if LProduto = nil then
    begin
      AMensagem :=
        'Produto portal ' + CodigoPortal.ToString +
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
        AMensagem :=
          'Estoque não localizado para o produto ' +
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

  LProdutos :=
    ACarrinho.GetValue<TJSONArray>('products');

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProdutoJSON := LProdutos.Items[I] as TJSONObject;

    CodigoPortal :=
      LProdutoJSON.GetValue<Integer>('id');

    QuantidadeSolicitada :=
      LProdutoJSON.GetValue<Integer>('quantity');

    LProduto :=
      FProdutoRepository.BuscarPorCodigoPortal(CodigoPortal);

    if LProduto = nil then
    begin
      AMensagem :=
        'Produto portal ' + CodigoPortal.ToString +
        ' não encontrado durante a reserva.';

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
          'A transação será cancelada.';

        Exit;
      end;
    finally
      LProduto.Free;
    end;
  end;

  Result := True;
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
    'Carrinho: ' +
    ACarrinho.GetValue<Integer>('id').ToString +
    sLineBreak +
    'Cliente (userId): ' +
    ACarrinho.GetValue<Integer>('userId').ToString +
    sLineBreak +
    'Total bruto: ' +
    ACarrinho.GetValue<Double>('total').ToString +
    sLineBreak +
    'Total com desconto: ' +
    ACarrinho.GetValue<Double>('discountedTotal').ToString +
    sLineBreak +
    'Produtos diferentes: ' +
    ACarrinho.GetValue<Integer>('totalProducts').ToString +
    sLineBreak +
    'Quantidade total: ' +
    ACarrinho.GetValue<Integer>('totalQuantity').ToString +
    sLineBreak + sLineBreak;

  LProdutos :=
    ACarrinho.GetValue<TJSONArray>('products');

  for I := 0 to LProdutos.Count - 1 do
  begin
    LProduto := LProdutos.Items[I] as TJSONObject;

    LTexto := LTexto +
      '----------------------------------------' +
      sLineBreak +
      'Produto ID: ' +
      LProduto.GetValue<Integer>('id').ToString +
      sLineBreak +
      'Nome: ' +
      LProduto.GetValue<string>('title') +
      sLineBreak +
      'Preço unitário: ' +
      LProduto.GetValue<Double>('price').ToString +
      sLineBreak +
      'Quantidade: ' +
      LProduto.GetValue<Integer>('quantity').ToString +
      sLineBreak +
      'Total bruto: ' +
      LProduto.GetValue<Double>('total').ToString +
      sLineBreak +
      'Desconto: ' +
      LProduto.GetValue<Double>('discountPercentage').ToString +
      '%' + sLineBreak +
      'Total líquido: ' +
      LProduto.GetValue<Double>('discountedTotal').ToString +
      sLineBreak + sLineBreak;
  end;

  ShowMessage(LTexto);
end;

function TImportacaoService.ValidarCliente(
  ACodigoPortal: Integer
): Boolean;
var
  Cliente: TCliente;
begin
  Cliente :=
    FClienteRepository.BuscarPorCodigoPortal(ACodigoPortal);

  Result := Cliente <> nil;

  Cliente.Free;
end;

end.
