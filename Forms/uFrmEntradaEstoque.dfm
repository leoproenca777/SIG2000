object frmEntradaEstoque: TfrmEntradaEstoque
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Entrada de Estoque'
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
    Height = 81
    Align = alTop
    Caption = 'Produto'
    ShowFrame = False
    TabOrder = 0
    object edtCodigo: TLabeledEdit
      Left = 16
      Top = 45
      Width = 121
      Height = 23
      EditLabel.Width = 81
      EditLabel.Height = 15
      EditLabel.Caption = 'C'#243'digo / Portal'
      Enabled = False
      ReadOnly = True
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
      Enabled = False
      ReadOnly = True
      TabOrder = 1
      Text = ''
    end
  end
  object gbEstoque: TGroupBox
    Left = 0
    Top = 81
    Width = 624
    Height = 80
    Align = alTop
    Caption = 'Estoque'
    ShowFrame = False
    TabOrder = 1
    object edtFisico: TLabeledEdit
      Left = 16
      Top = 42
      Width = 121
      Height = 23
      EditLabel.Width = 102
      EditLabel.Height = 15
      EditLabel.Caption = 'Estoque f'#237'sico atual'
      Enabled = False
      ReadOnly = True
      TabOrder = 0
      Text = ''
    end
    object edtReservado: TLabeledEdit
      Left = 152
      Top = 42
      Width = 121
      Height = 23
      EditLabel.Width = 96
      EditLabel.Height = 15
      EditLabel.Caption = 'Estoque reservado'
      Enabled = False
      ReadOnly = True
      TabOrder = 1
      Text = ''
    end
    object edtDisponivel: TLabeledEdit
      Left = 288
      Top = 42
      Width = 121
      Height = 23
      EditLabel.Width = 99
      EditLabel.Height = 15
      EditLabel.Caption = 'Estoque dispon'#237'vel'
      Enabled = False
      ReadOnly = True
      TabOrder = 2
      Text = ''
    end
  end
  object gbQuantidade: TGroupBox
    Left = 0
    Top = 161
    Width = 624
    Height = 72
    Align = alTop
    Caption = 'Quantidade a adicionar'
    ShowFrame = False
    TabOrder = 2
    object edtQuantidade: TLabeledEdit
      Left = 16
      Top = 42
      Width = 121
      Height = 23
      EditLabel.Width = 17
      EditLabel.Height = 15
      EditLabel.Caption = '> 0'
      TabOrder = 0
      Text = ''
    end
    object edtMotivo: TLabeledEdit
      Left = 152
      Top = 42
      Width = 456
      Height = 23
      EditLabel.Width = 38
      EditLabel.Height = 15
      EditLabel.Caption = 'Motivo'
      MaxLength = 200
      TabOrder = 1
      Text = ''
    end
  end
  object btnConfirmar: TButton
    Left = 400
    Top = 560
    Width = 115
    Height = 25
    Caption = 'Confirmar Entrada'
    TabOrder = 3
    OnClick = btnConfirmarClick
  end
  object btnCancelar: TButton
    Left = 534
    Top = 560
    Width = 75
    Height = 25
    Caption = 'Cancelar'
    TabOrder = 4
    OnClick = btnCancelarClick
  end
end
