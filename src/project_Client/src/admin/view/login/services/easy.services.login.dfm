inherited easyServicesLogin: TeasyServicesLogin
  Height = 130
  Width = 256
  inherited mtCadastro: TFDMemTable
    Left = 152
    Top = 40
    object mtCadastroid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object mtCadastronome: TWideStringField
      FieldName = 'nome'
      Origin = 'nome'
      Size = 60
    end
    object mtCadastrologin: TWideStringField
      FieldName = 'login'
      Origin = '"login"'
      Size = 30
    end
    object mtCadastrosenha: TWideStringField
      FieldName = 'senha'
      Origin = 'senha'
      Required = True
      Size = 256
    end
    object mtCadastroconfirmar_senha: TWideStringField
      FieldName = 'confirmar_senha'
      Origin = 'confirmar_senha'
      Size = 256
    end
    object mtCadastroemail: TWideStringField
      FieldName = 'email'
      Origin = 'email'
      Size = 100
    end
    object mtCadastrostatus: TSmallintField
      FieldName = 'status'
      Origin = 'status'
    end
  end
  inherited mtPesquisa: TFDMemTable
    Left = 64
    Top = 40
    object mtPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object mtPesquisanome: TWideStringField
      FieldName = 'nome'
      Origin = 'nome'
      Size = 60
    end
    object mtPesquisalogin: TWideStringField
      FieldName = 'login'
      Origin = '"login"'
      Size = 30
    end
    object mtPesquisastatus: TSmallintField
      FieldName = 'status'
      Origin = 'status'
    end
    object mtPesquisaemail: TWideStringField
      FieldName = 'email'
      Origin = 'email'
      Size = 100
    end
    object mtPesquisadata_cadastro: TDateField
      FieldName = 'data_cadastro'
      Origin = 'data_cadastro'
    end
    object mtPesquisadata_cancelamento: TDateField
      FieldName = 'data_cancelamento'
      Origin = 'data_cancelamento'
    end
  end
end
