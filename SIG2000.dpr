program SIG2000;

uses
  Vcl.Forms,
  uFrmPrincipal in 'uFrmPrincipal.pas' {Form1},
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
  uImportacaoService in 'Services\uImportacaoService.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TdmDados, dmDados);
  Application.Run;
end.
