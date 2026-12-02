program SIG2000;

uses
  Vcl.Forms,
  uFrmPrincipal in 'uFrmPrincipal.pas' {frmPrincipal},
  uDM in 'uDM.pas' {dmDados: TDataModule},
  uProduto in 'Models\uProduto.pas',
  uCliente in 'Models\uCliente.pas',
  uPedidoItem in 'Models\uPedidoItem.pas',
  uPedido in 'Models\uPedido.pas',
  uProdutoRepository in 'Repositories\uProdutoRepository.pas',
  uClienteRepository in 'Repositories\uClienteRepository.pas',
  uEstoqueRepository in 'Repositories\uEstoqueRepository.pas',
  uPedidoRepository in 'Repositories\uPedidoRepository.pas',
  uImportacaoTentativa in 'Models\uImportacaoTentativa.pas',
  uAPIAuth in 'API\uAPIAuth.pas',
  uAPICart in 'API\uAPICart.pas',
  uImportacaoRepository in 'Repositories\uImportacaoRepository.pas',
  uImportacaoService in 'Services\uImportacaoService.pas',
  uTesteConcorrencia in 'Tests\uTesteConcorrencia.pas',
  uFrmConsultaPedidos in 'Forms\uFrmConsultaPedidos.pas' {frmConsultaPedidos},
  uFrmConsultaClientes in 'Forms\uFrmConsultaClientes.pas' {frmConsultaClientes},
  uFrmCadastroCliente in 'Forms\uFrmCadastroCliente.pas' {frmCadastroCliente},
  uFrmCadastroProduto in 'Forms\uFrmCadastroProduto.pas' {frmCadastroProduto},
  uFrmConsultaProdutos in 'Forms\uFrmConsultaProdutos.pas' {frmConsultaProdutos},
  uEstoque in 'Models\uEstoque.pas',
  uFrmConsultaEstoque in 'Forms\uFrmConsultaEstoque.pas' {FrmConsultaEstoque},
  uFrmEntradaEstoque in 'Forms\uFrmEntradaEstoque.pas' {frmEntradaEstoque},
  uMovimentacaoEstoque in 'Models\uMovimentacaoEstoque.pas',
  uMovimentacaoEstoqueRepository in 'Repositories\uMovimentacaoEstoqueRepository.pas',
  uFrmHistoricoEstoque in 'Forms\uFrmHistoricoEstoque.pas' {frmHistoricoEstoque},
  uFrmImportacaoPedidos in 'Forms\uFrmImportacaoPedidos.pas' {FrmImportacaoPedidos};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.CreateForm(TdmDados, dmDados);
  Application.CreateForm(TfrmConsultaPedidos, frmConsultaPedidos);
  Application.CreateForm(TfrmConsultaClientes, frmConsultaClientes);
  Application.CreateForm(TfrmCadastroCliente, frmCadastroCliente);
  Application.CreateForm(TfrmCadastroProduto, frmCadastroProduto);
  Application.CreateForm(TfrmConsultaProdutos, frmConsultaProdutos);
  Application.CreateForm(TFrmConsultaEstoque, FrmConsultaEstoque);
  Application.CreateForm(TfrmEntradaEstoque, frmEntradaEstoque);
  Application.CreateForm(TfrmHistoricoEstoque, frmHistoricoEstoque);
  Application.CreateForm(TFrmImportacaoPedidos, FrmImportacaoPedidos);
  Application.Run;
end.
