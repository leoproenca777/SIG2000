object FrmConsultaEstoque: TFrmConsultaEstoque
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Consulta de Estoque'
  ClientHeight = 594
  ClientWidth = 952
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object gbCabecalho: TGroupBox
    Left = 0
    Top = 0
    Width = 952
    Height = 105
    Align = alTop
    Caption = 'Filtros'
    ShowFrame = False
    TabOrder = 0
    ExplicitWidth = 624
    object edtCodigo: TLabeledEdit
      Left = 17
      Top = 40
      Width = 121
      Height = 23
      EditLabel.Width = 81
      EditLabel.Height = 15
      EditLabel.Caption = 'Codigo / Portal'
      TabOrder = 0
      Text = ''
    end
    object edtProduto: TLabeledEdit
      Left = 153
      Top = 40
      Width = 456
      Height = 23
      EditLabel.Width = 43
      EditLabel.Height = 15
      EditLabel.Caption = 'Produto'
      TabOrder = 1
      Text = ''
    end
    object btnPesquisar: TButton
      Left = 153
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Pesquisar'
      TabOrder = 2
      OnClick = btnPesquisarClick
    end
    object btnEntrada: TButton
      Left = 270
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Entrada'
      TabOrder = 3
      OnClick = btnEntradaClick
    end
    object btnSaida: TButton
      Left = 387
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Sa'#237'da'
      TabOrder = 4
      OnClick = btnSaidaClick
    end
    object btnAjustar: TButton
      Left = 504
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Ajustar'
      TabOrder = 5
      OnClick = btnAjustarClick
    end
  end
  object gbLista: TGroupBox
    Left = 0
    Top = 105
    Width = 952
    Height = 489
    Align = alClient
    Caption = 'Estoque dos Produtos'
    ShowFrame = False
    TabOrder = 1
    ExplicitWidth = 624
    object dbgEstoque: TDBGrid
      Left = 2
      Top = 17
      Width = 948
      Height = 470
      Align = alClient
      ReadOnly = True
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
end
