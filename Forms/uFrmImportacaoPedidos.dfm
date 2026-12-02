object FrmImportacaoPedidos: TFrmImportacaoPedidos
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Importa'#231#227'o de Pedidos'
  ClientHeight = 594
  ClientWidth = 1126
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
  object gbImportacao: TGroupBox
    Left = 0
    Top = 0
    Width = 1126
    Height = 63
    Align = alTop
    ShowFrame = False
    TabOrder = 0
    object LabeledEdit1: TLabeledEdit
      Left = 16
      Top = 29
      Width = 121
      Height = 23
      EditLabel.Width = 71
      EditLabel.Height = 15
      EditLabel.Caption = 'Pedido Portal'
      TabOrder = 0
      Text = ''
    end
    object btnImportar: TButton
      Left = 152
      Top = 28
      Width = 75
      Height = 25
      Caption = 'Importar'
      TabOrder = 1
      OnClick = btnImportarClick
    end
    object btnAtualizar: TButton
      Left = 348
      Top = 28
      Width = 89
      Height = 25
      Caption = 'Atualizar Lista'
      TabOrder = 2
      OnClick = btnAtualizarClick
    end
    object btnReprocessar: TButton
      Left = 243
      Top = 28
      Width = 89
      Height = 25
      Caption = 'Reprocessar'
      TabOrder = 3
      OnClick = btnReprocessarClick
    end
    object Button1: TButton
      Left = 456
      Top = 27
      Width = 129
      Height = 25
      Caption = 'teste erro 404 e 503'
      TabOrder = 4
      OnClick = Button1Click
    end
  end
  object gbHistorico: TGroupBox
    Left = 0
    Top = 63
    Width = 1126
    Height = 531
    Align = alClient
    Caption = 'Hist'#243'rico de Importa'#231#245'es'
    ShowFrame = False
    TabOrder = 1
    object dbgHistorico: TDBGrid
      Left = 2
      Top = 17
      Width = 1122
      Height = 512
      Align = alClient
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
  object dsHistorico: TDataSource
    Left = 568
    Top = 95
  end
end
