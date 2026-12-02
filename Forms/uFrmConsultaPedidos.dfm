object frmConsultaPedidos: TfrmConsultaPedidos
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Consulta de Pedidos'
  ClientHeight = 594
  ClientWidth = 983
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object gbCabecalho: TGroupBox
    Left = 0
    Top = 0
    Width = 983
    Height = 65
    Align = alTop
    Caption = 'Filtros'
    ShowFrame = False
    TabOrder = 0
    ExplicitWidth = 624
    object edtPedido: TLabeledEdit
      Left = 16
      Top = 37
      Width = 121
      Height = 23
      EditLabel.Width = 71
      EditLabel.Height = 15
      EditLabel.Caption = 'Pedido Portal'
      TabOrder = 0
      Text = ''
    end
    object edtCliente: TLabeledEdit
      Left = 152
      Top = 37
      Width = 336
      Height = 23
      EditLabel.Width = 37
      EditLabel.Height = 15
      EditLabel.Caption = 'Cliente'
      TabOrder = 1
      Text = ''
    end
    object btnPesquisar: TButton
      Left = 503
      Top = 37
      Width = 105
      Height = 25
      Caption = 'Pesquisar'
      TabOrder = 2
      OnClick = btnPesquisarClick
    end
  end
  object gbPedidos: TGroupBox
    Left = 0
    Top = 65
    Width = 983
    Height = 251
    Align = alTop
    Caption = 'Pedidos'
    ShowFrame = False
    TabOrder = 1
    ExplicitWidth = 624
    object dbgPedidos: TDBGrid
      Left = 2
      Top = 17
      Width = 979
      Height = 232
      Align = alTop
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
  object gbItens: TGroupBox
    Left = 0
    Top = 316
    Width = 983
    Height = 278
    Align = alClient
    Caption = 'Itens'
    ShowFrame = False
    TabOrder = 2
    ExplicitWidth = 624
    object dbgItens: TDBGrid
      Left = 2
      Top = 17
      Width = 979
      Height = 259
      Align = alClient
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
  object dsPedidos: TDataSource
    Left = 576
    Top = 96
  end
  object dsItens: TDataSource
    Left = 576
    Top = 152
  end
end
