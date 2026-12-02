object frmHistoricoEstoque: TfrmHistoricoEstoque
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Hist'#243'rico de Movimenta'#231#227'o de Estoque'
  ClientHeight = 594
  ClientWidth = 1034
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  TextHeight = 15
  object gbProduto: TGroupBox
    Left = 0
    Top = 0
    Width = 1034
    Height = 169
    Align = alTop
    Caption = 'Filtros'
    ShowFrame = False
    TabOrder = 0
    ExplicitWidth = 624
    object lblTipo: TLabel
      Left = 16
      Top = 83
      Width = 105
      Height = 15
      Caption = 'Tipo de movimento'
    end
    object edtCodigo: TLabeledEdit
      Left = 16
      Top = 45
      Width = 121
      Height = 23
      EditLabel.Width = 81
      EditLabel.Height = 15
      EditLabel.Caption = 'C'#243'digo / Portal'
      TabOrder = 0
      Text = ''
    end
    object edtDescricao: TLabeledEdit
      Left = 152
      Top = 45
      Width = 456
      Height = 23
      EditLabel.Width = 51
      EditLabel.Height = 15
      EditLabel.Caption = 'Descri'#231#227'o'
      TabOrder = 1
      Text = ''
    end
    object cmbTipo: TComboBox
      Left = 16
      Top = 104
      Width = 592
      Height = 23
      Style = csDropDownList
      TabOrder = 2
    end
    object btnPesquisar: TButton
      Left = 503
      Top = 144
      Width = 105
      Height = 25
      Caption = 'Pesquisar'
      TabOrder = 3
      OnClick = btnPesquisarClick
    end
  end
  object gbMovimento: TGroupBox
    Left = 0
    Top = 169
    Width = 1034
    Height = 425
    Align = alClient
    Caption = 'Movimenta'#231#245'es'
    ShowFrame = False
    TabOrder = 1
    ExplicitWidth = 624
    object dbgMovimento: TDBGrid
      Left = 2
      Top = 17
      Width = 1030
      Height = 406
      Align = alClient
      DataSource = dsHistorico
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = []
    end
  end
  object dsHistorico: TDataSource
    DataSet = cdsHistorico
    Left = 552
    Top = 209
  end
  object cdsHistorico: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 552
    Top = 265
  end
end
