object frmCadastroProduto: TfrmCadastroProduto
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Cadastro de Produtos'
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
  OnShow = FormShow
  TextHeight = 15
  object gbProduto: TGroupBox
    Left = 0
    Top = 0
    Width = 624
    Height = 594
    Align = alClient
    Caption = 'Dados'
    ShowFrame = False
    TabOrder = 0
    object edtCodigoPortal: TLabeledEdit
      Left = 16
      Top = 37
      Width = 121
      Height = 23
      EditLabel.Width = 81
      EditLabel.Height = 15
      EditLabel.Caption = 'Codigo / Portal'
      TabOrder = 0
      Text = ''
    end
    object btnSalvar: TButton
      Left = 440
      Top = 560
      Width = 75
      Height = 25
      Caption = 'Salvar'
      TabOrder = 1
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 534
      Top = 560
      Width = 75
      Height = 25
      Caption = 'Cancelar'
      TabOrder = 2
      OnClick = btnCancelarClick
    end
    object edtDescricao: TLabeledEdit
      Left = 152
      Top = 37
      Width = 456
      Height = 23
      EditLabel.Width = 51
      EditLabel.Height = 15
      EditLabel.Caption = 'Descri'#231#227'o'
      TabOrder = 3
      Text = ''
    end
  end
end
