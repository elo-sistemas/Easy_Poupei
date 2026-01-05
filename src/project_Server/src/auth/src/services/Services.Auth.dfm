inherited ServiceAuth: TServiceAuth
  Height = 161
  Width = 333
  inherited FDConnection: TFDConnection
    Params.Strings = (
      'Server='
      'Port='
      'DriverID=PG')
  end
  inherited FDPhysPgDriverLink1: TFDPhysPgDriverLink
    Left = 240
  end
  object qryLogin: TFDQuery
    Connection = FDConnection
    SQL.Strings = (
      'SELECT'
      '    id,'
      '    senha'
      'FROM'
      '    easy_usuario'
      'WHERE'
      '    email =:email'
      '    AND status in(0,2)'
      '    AND SENHA IS NOT NULL')
    Left = 144
    Top = 40
    ParamData = <
      item
        Name = 'EMAIL'
        ParamType = ptInput
      end>
    object qryLoginid: TLargeintField
      FieldName = 'id'
      Origin = 'id'
      ProviderFlags = [pfInUpdate, pfInWhere, pfInKey]
    end
    object qryLoginsenha: TWideStringField
      FieldName = 'senha'
      Origin = 'senha'
      Size = 256
    end
  end
end
