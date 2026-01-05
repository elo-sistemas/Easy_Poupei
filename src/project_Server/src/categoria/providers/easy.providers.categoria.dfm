inherited easyProvidersCategoria: TeasyProvidersCategoria
  inherited FDConnection: TFDConnection
    Params.Strings = (
      'Server='
      'Port='
      'DriverID=PG')
  end
  inherited qryPesquisa: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    id,'
      '    id_usuario,'
      '    descricao'
      'FROM'
      '    easy_categoria'
      'WHERE'
      '    id_usuario =:id_usuario    '
      '   ')
    ParamData = <
      item
        Name = 'ID_USUARIO'
        ParamType = ptInput
      end>
    object qryPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryPesquisaid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object qryPesquisadescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
  end
  inherited qryRecordCount: TFDQuery
    SQL.Strings = (
      'SELECT count(id) as count'
      'FROM'
      '    easy_categoria'
      'WHERE'
      '    id_usuario =:id_usuario'
      '    ')
    ParamData = <
      item
        Name = 'ID_USUARIO'
        ParamType = ptInput
      end>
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
      '    descricao'
      'FROM'
      '    easy_categoria')
    object qryCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryCadastroid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object qryCadastrodescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
  end
end
