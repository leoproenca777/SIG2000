object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'frmPrincipal'
  ClientHeight = 441
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = mmPrincipal
  Position = poScreenCenter
  TextHeight = 15
  object mmPrincipal: TMainMenu
    Left = 328
    Top = 72
    object mmImportacao: TMenuItem
      Caption = 'Importa'#231#227'o'
      object mmImportacaoPedido: TMenuItem
        Caption = 'Pedido'
        OnClick = mmImportacaoPedidoClick
      end
      object mmTesteConcorrencia: TMenuItem
        Caption = 'Teste de Concorr'#234'ncia'
        OnClick = mmTesteConcorrenciaClick
      end
    end
    object Consulta1: TMenuItem
      Caption = 'Consulta'
      object mmConsultaPedidos: TMenuItem
        Caption = 'Pedidos'
        OnClick = mmConsultaPedidosClick
      end
      object mmConsultaClientes: TMenuItem
        Caption = 'Clientes'
        OnClick = mmConsultaClientesClick
      end
      object mmConsultaProdutos: TMenuItem
        Caption = 'Produtos'
        OnClick = mmConsultaProdutosClick
      end
      object mmConsultaEstoque: TMenuItem
        Caption = 'Estoque'
        OnClick = mmConsultaEstoqueClick
      end
      object mmConsultaHistoricoEstoque: TMenuItem
        Caption = 'Hist'#243'rico de Estoque'
        OnClick = mmConsultaHistoricoEstoqueClick
      end
    end
  end
end
