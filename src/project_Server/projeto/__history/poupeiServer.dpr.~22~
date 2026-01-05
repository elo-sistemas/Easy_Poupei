program poupeiServer;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  FireDAC.Phys,
  DataSet.Serialize.Config,
  Horse,
  Horse.Jhonson,
  Horse.HandleException,
  Horse.OctetStream,
  Horse.JWT,
  DAO.Connection in '..\..\..\comun\units\DAO.Connection.pas',
  providers.connection in '..\src\providers\providers.connection.pas' {ProvidersConnection: TDataModule},
  providers.cadastro in '..\src\providers\providers.cadastro.pas' {ProvidersCadastro: TDataModule},
  eaasy.model.conexao in '..\src\model\conexao\eaasy.model.conexao.pas',
  easy.model.conexao.interfaces in '..\src\model\conexao\easy.model.conexao.interfaces.pas',
  easy.providers.usuario in '..\src\usuario\providers\easy.providers.usuario.pas' {easyProvidersUsuario: TDataModule},
  easy.controller.usuario in '..\src\usuario\controller\easy.controller.usuario.pas',
  ToastMessage in '..\..\..\comun\units\ToastMessage.pas',
  easy.providers.categoria in '..\src\categoria\providers\easy.providers.categoria.pas' {easyProvidersCategoria: TDataModule},
  easy.controller.categoria in '..\src\categoria\controller\easy.controller.categoria.pas',
  easy.providers.lancamento in '..\src\lancamento\providers\easy.providers.lancamento.pas' {easyProvidersLancamento: TDataModule},
  easy.controller.lancamento in '..\src\lancamento\controller\easy.controller.lancamento.pas',
  easy.providers.config in '..\src\config\providers\easy.providers.config.pas' {easyProvidersConfig: TDataModule},
  easy.controller.config in '..\src\config\controllers\easy.controller.config.pas';

begin
   Writeln('Servidor Poupei');

   THorse
     .Use(Jhonson())
     .Use(HandleException)
     .Use(OctetStream);

   TDataSetSerializeConfig.GetInstance.CaseNameDefinition      := cndLower;
   TDataSetSerializeConfig.GetInstance.Import.DecimalSeparator := '.';

   easy.controller.usuario.Registry;
   easy.controller.categoria.Registry;
   easy.controller.lancamento.Registry;
   easy.controller.config.Registry;

   THorse.Listen(3001);

end.
