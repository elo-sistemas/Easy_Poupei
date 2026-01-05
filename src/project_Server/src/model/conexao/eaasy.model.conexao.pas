unit eaasy.model.conexao;

interface

uses
   easy.model.conexao.interfaces, FireDAC.Stan.Intf, FireDAC.Stan.Option,
   FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
   FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.VCLUI.Wait,
   Data.DB, FireDAC.Comp.Client, FireDAC.Phys.PG, System.SysUtils, System.IniFiles;

type
   TModelConexao = class(TInterfacedObject, iConexao)
      private

      public
         constructor Create(FConnection: TFDConnection);
         destructor Destroy; override;
         Class function New(FConnection: TFDConnection): iConexao;
         function Connection: TCustomConnection;
         function LerIni(Chave1, Chave2: String; ValorPadrao: String = ''): string;

      end;

implementation

{ TModelConexao }

function TModelConexao.Connection: TCustomConnection;
begin
   Result := TCustomConnection.Create(nil);
end;

constructor TModelConexao.create(FConnection: TFDConnection);
var
   LParametro: String;
begin
   FConnection.Params.Clear;
   FConnection.Params.Values['DriverID']  := 'PG';
   FConnection.Params.Values['Port']      := LerIni('banco','Port');
   FConnection.Params.Values['Database']  := LerIni('banco','Database');
   FConnection.Params.Values['User_name'] := LerIni('banco','User_Name');
   FConnection.Params.Values['Password']  := LerIni('banco','Password');

   LParametro := LerIni('banco','Parametro');

   if (LParametro = '0') then
      FConnection.Params.Values['Local']  := LerIni('banco','Local')
   else
      FConnection.Params.Values['Server'] := LerIni('banco','Server');

   FConnection.Connected := True;
end;

destructor TModelConexao.Destroy;
begin

  inherited;
end;

function TModelConexao.LerIni(Chave1, Chave2, ValorPadrao: String): string;
var
  Arquivo: String;
  FileIni: TIniFile;
begin
   Arquivo := ExtractFileDir(GetCurrentDir)+'\bin\' + 'conexao.ini';
   result  := ValorPadrao;
   try
      FileIni := TIniFile.Create(Arquivo);
      if FileExists(Arquivo) then
        result := FileIni.ReadString(Chave1, Chave2, ValorPadrao);
   finally
      FreeAndNil(FileIni)
   end;

end;

class function TModelConexao.New(FConnection: TFDConnection): iConexao;
begin
   Result := Self.create(FConnection);

end;

end.

