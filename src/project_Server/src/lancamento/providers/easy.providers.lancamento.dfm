inherited easyProvidersLancamento: TeasyProvidersLancamento
  Height = 181
  Width = 403
  inherited FDConnection: TFDConnection
    Params.Strings = (
      'Port='
      'Server=141.11.128.7'
      'Database=POUPEI'
      'User_Name=postgres'
      'Password=P@ssword'
      'DriverID=PG')
    Connected = True
  end
  inherited qryPesquisa: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    el.id,'
      '    el.id_usuario,'
      '    el.id_categoria,'
      '    el.descricao,'
      '    el.valor,'
      '    el.tipo,'
      '    el.data_lancamento,'
      '    ec.descricao as categoria'
      'FROM'
      
        '    easy_lancamento el inner join easy_categoria ec on ec.id = e' +
        'l.id_categoria'
      'WHERE'
      '    el.id_usuario =:id_usuario')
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
    object qryPesquisaid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object qryPesquisadescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
    object qryPesquisavalor: TBCDField
      FieldName = 'valor'
      Origin = 'valor'
      Precision = 13
    end
    object qryPesquisatipo: TLargeintField
      FieldName = 'tipo'
      Origin = 'tipo'
    end
    object qryPesquisadata_lancamento: TDateField
      FieldName = 'data_lancamento'
      Origin = 'data_lancamento'
    end
    object qryPesquisacategoria: TWideStringField
      AutoGenerateValue = arDefault
      FieldName = 'categoria'
      Origin = 'categoria'
      Size = 100
    end
  end
  inherited qryRecordCount: TFDQuery
    SQL.Strings = (
      'SELECT'
      '    COUNT(el.id) AS count'
      'FROM'
      
        '    easy_lancamento el inner join easy_categoria ec on ec.id = e' +
        'l.id_categoria'
      'WHERE'
      '    el.id_usuario =:id_usuario')
    Left = 174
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
      '    id_categoria,'
      '    descricao,'
      '    valor,'
      '    tipo,'
      '    data_lancamento'
      'FROM'
      '    easy_lancamento')
    Left = 268
    Top = 99
    object qryCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryCadastroid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object qryCadastroid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object qryCadastrodescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
    object qryCadastrovalor: TBCDField
      FieldName = 'valor'
      Origin = 'valor'
      Precision = 13
    end
    object qryCadastrotipo: TLargeintField
      FieldName = 'tipo'
      Origin = 'tipo'
    end
    object qryCadastrodata_lancamento: TDateField
      FieldName = 'data_lancamento'
      Origin = 'data_lancamento'
    end
  end
  object qryAux: TFDQuery
    CachedUpdates = True
    Connection = FDConnection
    SQL.Strings = (
      'SELECT'
      '    el.id_categoria,'
      '    CASE'
      '        WHEN el.tipo = 0 THEN '#39'DESPESA'#39
      '        ELSE '#39'RECEITA'#39
      '    END tipo,'
      '    ec.descricao AS categoria,'
      '    SUM(el.valor) AS valor_lancamento'
      'FROM'
      '    easy_lancamento el'
      '    INNER JOIN easy_categoria ec ON ec.id = el.id_categoria'
      'WHERE'
      '    el.id_usuario =:id_usuario'
      '')
    Left = 340
    Top = 99
    ParamData = <
      item
        Name = 'ID_USUARIO'
        ParamType = ptInput
      end>
    object qryAuxid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object qryAuxtipo: TWideMemoField
      AutoGenerateValue = arDefault
      FieldName = 'tipo'
      Origin = 'tipo'
      BlobType = ftWideMemo
    end
    object qryAuxcategoria: TWideStringField
      AutoGenerateValue = arDefault
      FieldName = 'categoria'
      Origin = 'categoria'
      Size = 100
    end
    object qryAuxvalor_lancamento: TFMTBCDField
      AutoGenerateValue = arDefault
      FieldName = 'valor_lancamento'
      Origin = 'valor_lancamento'
      Precision = 64
      Size = 64
    end
  end
end
