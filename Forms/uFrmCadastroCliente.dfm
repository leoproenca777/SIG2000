object frmCadastroCliente: TfrmCadastroCliente
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Cadastro de Clientes'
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
  OnShow = FormShow
  TextHeight = 15
  object pnDetalhe: TPanel
    Left = 0
    Top = 0
    Width = 624
    Height = 594
    Align = alClient
    TabOrder = 0
    object edtCliente: TLabeledEdit
      Left = 153
      Top = 24
      Width = 456
      Height = 23
      EditLabel.Width = 33
      EditLabel.Height = 15
      EditLabel.Caption = 'Nome'
      TabOrder = 1
      Text = ''
    end
    object edtCodigo: TLabeledEdit
      Left = 17
      Top = 24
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
      Top = 552
      Width = 75
      Height = 25
      Caption = 'Salvar'
      TabOrder = 2
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 534
      Top = 552
      Width = 75
      Height = 25
      Caption = 'Cancelar'
      TabOrder = 3
      OnClick = btnCancelarClick
    end
  end
end
