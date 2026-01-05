inherited easyProvidersUsuario: TeasyProvidersUsuario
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
      '    nome,'
      '    login,'
      '    status,'
      '    email,'
      '    data_cadastro,'
      '    data_cancelamento'
      'FROM'
      '    easy_usuario'
      'WHERE'
      '    status in(0,2)')
    object qryPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryPesquisanome: TWideStringField
      FieldName = 'nome'
      Origin = 'nome'
      Size = 60
    end
    object qryPesquisalogin: TWideStringField
      FieldName = 'login'
      Origin = '"login"'
      Size = 30
    end
    object qryPesquisastatus: TSmallintField
      FieldName = 'status'
      Origin = 'status'
    end
    object qryPesquisaemail: TWideStringField
      FieldName = 'email'
      Origin = 'email'
      Size = 100
    end
    object qryPesquisadata_cadastro: TDateField
      FieldName = 'data_cadastro'
      Origin = 'data_cadastro'
    end
    object qryPesquisadata_cancelamento: TDateField
      FieldName = 'data_cancelamento'
      Origin = 'data_cancelamento'
    end
  end
  inherited qryRecordCount: TFDQuery
    SQL.Strings = (
      'SELECT count(id) as count'
      'from easy_usuario'
      'where status = 0')
    object qryRecordCountcount: TLargeintField
      AutoGenerateValue = arDefault
      FieldName = 'count'
      Origin = 'count'
      ReadOnly = True
    end
  end
  inherited qryCadastro: TFDQuery
    BeforePost = qryCadastroBeforePost
    SQL.Strings = (
      'SELECT'
      '    id,'
      '    nome,'
      '    login,'
      '    senha,'
      '    confirmar_senha,'
      '    email'
      'FROM'
      '    easy_usuario'
      '')
    object qryCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryCadastronome: TWideStringField
      FieldName = 'nome'
      Origin = 'nome'
      Size = 60
    end
    object qryCadastrologin: TWideStringField
      FieldName = 'login'
      Origin = '"login"'
      Size = 30
    end
    object qryCadastrosenha: TWideStringField
      FieldName = 'senha'
      Origin = 'senha'
      Size = 256
    end
    object qryCadastroemail: TWideStringField
      FieldName = 'email'
      Origin = 'email'
      Size = 100
    end
    object qryCadastroconfirmar_senha: TWideStringField
      FieldName = 'confirmar_senha'
      Origin = 'confirmar_senha'
      Size = 256
    end
  end
end
