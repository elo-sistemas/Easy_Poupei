object ProvidersConnection: TProvidersConnection
  OnCreate = DataModuleCreate
  Height = 150
  Width = 265
  object FDConnection: TFDConnection
    Params.Strings = (
      'Server='
      'DriverID=PG')
    LoginPrompt = False
    Left = 64
    Top = 40
  end
  object FDPhysPgDriverLink1: TFDPhysPgDriverLink
    VendorLib = 'C:\elo_Easy\poupei\bin\lib\libpq.dll'
    Left = 168
    Top = 40
  end
end
