object dmDados: TdmDados
  Height = 480
  Width = 640
  object FDConnection: TFDConnection
    Params.Strings = (
      'Server=localhost'
      'Port=3050'
      'Database=C:\Projetos\SIG2000\DB\SIG2000.FDB'
      'User_Name=SYSDBA'
      'Password=masterkey'
      'CharacterSet=UTF8'
      'DriverID=FB')
    LoginPrompt = False
    Left = 40
    Top = 16
  end
  object FDPhysFBDriverLink: TFDPhysFBDriverLink
    Left = 152
    Top = 16
  end
end
