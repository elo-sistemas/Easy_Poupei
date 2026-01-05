inherited easyProvidersConfig: TeasyProvidersConfig
  inherited qryPesquisa: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    id,'
      '    id_usuario,'
      '    biometria,'
      '    id_serial'
      'FROM'
      '    easy_config'
      ' '
      '    '
      ''
      '    ')
    object qryPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryPesquisaid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object qryPesquisabiometria: TLargeintField
      FieldName = 'biometria'
      Origin = 'biometria'
    end
    object qryPesquisaid_serial: TWideStringField
      FieldName = 'id_serial'
      Origin = 'id_serial'
      Size = 100
    end
  end
  inherited qryRecordCount: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    COUNT(id) AS count'
      'FROM'
      '    easy_config    '
      '')
    object qryRecordCountcount: TLargeintField
      AutoGenerateValue = arDefault
      FieldName = 'count'
      Origin = 'count'
      ReadOnly = True
    end
  end
  inherited qryCadastro: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    id,'
      '    id_usuario,'
      '    biometria,'
      '    id_serial'
      'FROM'
      '    easy_config')
    object qryCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryCadastroid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object qryCadastrobiometria: TLargeintField
      FieldName = 'biometria'
      Origin = 'biometria'
    end
    object qryCadastroid_serial: TWideStringField
      FieldName = 'id_serial'
      Origin = 'id_serial'
      Size = 100
    end
  end
end
