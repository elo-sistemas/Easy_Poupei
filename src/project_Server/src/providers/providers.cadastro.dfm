inherited ProvidersCadastro: TProvidersCadastro
  Height = 173
  Width = 321
  inherited FDConnection: TFDConnection
    Left = 40
    Top = 24
  end
  inherited FDPhysPgDriverLink1: TFDPhysPgDriverLink
    Top = 24
  end
  object qryPesquisa: TFDQuery
    CachedUpdates = True
    Connection = FDConnection
    Left = 80
    Top = 100
  end
  object qryRecordCount: TFDQuery
    CachedUpdates = True
    Connection = FDConnection
    Left = 158
    Top = 100
  end
  object qryCadastro: TFDQuery
    CachedUpdates = True
    Connection = FDConnection
    Left = 236
    Top = 100
  end
end
