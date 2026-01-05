program Auth;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  Horse,
  Horse.Jhonson,
  Horse.HandleException,
  Providers.Connection in '..\src\providers\Providers.Connection.pas' {ProvidersConnection: TDataModule},
  Services.Auth in '..\src\services\Services.Auth.pas' {ServiceAuth: TDataModule},
  Controllers.Auth in '..\src\controllers\Controllers.Auth.pas',
  eaasy.model.conexao in '..\..\model\conexao\eaasy.model.conexao.pas',
  easy.model.conexao.interfaces in '..\..\model\conexao\easy.model.conexao.interfaces.pas';

begin
   Writeln('Servidor de autenticação');

   THorse
     .Use(Jhonson())
     .Use(HandleException);

   Controllers.Auth.Registry;

  THorse.Listen(8000);

end.
