unit easy.model.conexao.interfaces;

interface

uses
  Data.DB,
  System.JSON;

type
  iConexao = interface
     ['{817611CE-13CD-4792-B94D-99F49B22683E}']
     function Connection: TCustomConnection;
  end;

  iLerIni = interface
     ['{CBF4A867-8EB7-4833-8D0C-C68684EF9EE6}']
     function LerIni(Chave1, Chave2: String; ValorPadrao: String = ''): iLerIni; overload;
  end;

  iEntidade = interface
  ['{02A6DFB7-8822-4BB5-83A2-1D9839EA6FF9}']
    function Append(const AJson: TJSONObject): iEntidade;
  end;



implementation

end.
