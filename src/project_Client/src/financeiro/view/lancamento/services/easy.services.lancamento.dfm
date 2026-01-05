inherited easyServicesLancamento: TeasyServicesLancamento
  Height = 134
  Width = 293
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
    object mtCadastroid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object mtCadastrodescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
    object mtCadastrovalor: TBCDField
      FieldName = 'valor'
      Origin = 'valor'
      Precision = 13
    end
    object mtCadastrotipo: TLargeintField
      FieldName = 'tipo'
      Origin = 'tipo'
    end
    object mtCadastrodata_lancamento: TDateField
      FieldName = 'data_lancamento'
      Origin = 'data_lancamento'
    end
  end
  inherited mtPesquisa: TFDMemTable
    object mtPesquisaid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object mtPesquisaid_usuario: TLargeintField
      FieldName = 'id_usuario'
      Origin = 'id_usuario'
    end
    object mtPesquisaid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object mtPesquisadescricao: TWideStringField
      FieldName = 'descricao'
      Origin = 'descricao'
      Size = 100
    end
    object mtPesquisavalor: TBCDField
      FieldName = 'valor'
      Origin = 'valor'
      Precision = 13
    end
    object mtPesquisatipo: TLargeintField
      FieldName = 'tipo'
      Origin = 'tipo'
    end
    object mtPesquisadata_lancamento: TDateField
      FieldName = 'data_lancamento'
      Origin = 'data_lancamento'
    end
    object mtPesquisacategoria: TWideStringField
      AutoGenerateValue = arDefault
      FieldName = 'categoria'
      Origin = 'categoria'
      Size = 100
    end
  end
  object mtAux: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 224
    Top = 56
    object mtAuxid_categoria: TLargeintField
      FieldName = 'id_categoria'
      Origin = 'id_categoria'
    end
    object mtAuxtipo: TWideMemoField
      AutoGenerateValue = arDefault
      FieldName = 'tipo'
      Origin = 'tipo'
      BlobType = ftWideMemo
    end
    object mtAuxcategoria: TWideStringField
      AutoGenerateValue = arDefault
      FieldName = 'categoria'
      Origin = 'categoria'
      Size = 100
    end
    object mtAuxvalor_lancamento: TFMTBCDField
      AutoGenerateValue = arDefault
      FieldName = 'valor_lancamento'
      Origin = 'valor_lancamento'
      Precision = 64
      Size = 64
    end
  end
end
