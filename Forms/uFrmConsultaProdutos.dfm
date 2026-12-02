object frmConsultaProdutos: TfrmConsultaProdutos
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  Caption = 'Consulta de Produtos'
  ClientHeight = 594
  ClientWidth = 624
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
    Width = 624
    Height = 105
    Align = alTop
    Caption = 'Filtros'
    ShowFrame = False
    TabOrder = 0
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
    object btnCadastrar: TButton
      Left = 270
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Cadastrar'
      TabOrder = 3
      OnClick = btnCadastrarClick
    end
    object btnEditar: TButton
      Left = 387
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Editar'
      TabOrder = 4
      OnClick = btnEditarClick
    end
    object btnExcluir: TButton
      Left = 504
      Top = 72
      Width = 105
      Height = 25
      Caption = 'Excluir'
      TabOrder = 5
      OnClick = btnExcluirClick
    end
  end
  object gbDetalhe: TGroupBox
    Left = 0
    Top = 105
    Width = 624
    Height = 489
    Align = alClient
    Caption = 'Filtros'
    ShowFrame = False
    TabOrder = 1
    object dbgProdutos: TDBGrid
      Left = 2
      Top = 17
      Width = 620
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
