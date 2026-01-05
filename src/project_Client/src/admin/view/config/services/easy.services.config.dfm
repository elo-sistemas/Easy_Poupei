inherited easyServicesConfig: TeasyServicesConfig
  inherited mtCadastro: TFDMemTable
    object mtCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object mtCadastroid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object mtCadastrobiometria: TLargeintField
      FieldName = 'biometria'
      Origin = 'biometria'
    end
    object mtCadastroid_serial: TWideStringField
      FieldName = 'id_serial'
      Origin = 'id_serial'
      Size = 100
    end
  end
  inherited mtPesquisa: TFDMemTable
    Left = 64
    object mtPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object mtPesquisaid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object mtPesquisabiometria: TLargeintField
      FieldName = 'biometria'
      Origin = 'biometria'
    end
    object mtPesquisaid_serial: TWideStringField
      FieldName = 'id_serial'
      Origin = 'id_serial'
      Size = 100
    end
  end
end
