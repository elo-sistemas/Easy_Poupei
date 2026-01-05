program poupei;

uses
  System.StartUpCopy,
  FMX.Forms,
  easy.poupei.assinatura in '..\src\admin\view\assinatura\easy.poupei.assinatura.pas' {easyPoupeiAssinatura},
  easy.poupei.categoria in '..\src\admin\view\categoria\easy.poupei.categoria.pas' {easyPoupeiCategoria},
  easy.poupei.categoria.pesq in '..\src\admin\view\categoria\easy.poupei.categoria.pesq.pas' {easyPoupeiCategoriaPesq},
  easy.services.categoria in '..\src\admin\view\categoria\services\easy.services.categoria.pas',
  Services.Base in '..\src\services\Services.Base.pas' {ServiceBase: TDataModule},
  Services.Base.Cadastro in '..\src\services\Services.Base.Cadastro.pas' {SevicesBaseCadastro: TDataModule},
  easy.poupei.config in '..\src\admin\view\config\easy.poupei.config.pas' {EasyPoupeiFormConfig},
  easy.poupei.login in '..\src\admin\view\login\login\easy.poupei.login.pas' {easyPoupeiLogin},
  easy.poupei.senha in '..\src\admin\view\login\senha\easy.poupei.senha.pas' {easyPoupeiSenha},
  easy.poupei.form.principal in '..\src\admin\view\principal\easy.poupei.form.principal.pas' {easyPoupeiFormPrincipal},
  easy.poupei.lancamento in '..\src\financeiro\view\lancamento\easy.poupei.lancamento.pas' {easyPoupeiLancamento},
  easy.services.lancamento in '..\src\financeiro\view\lancamento\services\easy.services.lancamento.pas' {easyServicesLancamento: TDataModule},
  Providers.Session in '..\src\providers\Providers.Session.pas',
  Providers.Models.Token in '..\src\providers\models\Providers.Models.Token.pas',
  easy.services.login in '..\src\admin\view\login\services\easy.services.login.pas' {easyServicesLogin: TDataModule},
  DAO.Connection in '..\..\..\comun\units\DAO.Connection.pas',
  uCombobox in '..\..\..\comun\units\uCombobox.pas',
  uFancyDialog in '..\..\..\comun\units\uFancyDialog.pas',
  uFunctions in '..\..\..\comun\units\uFunctions.pas',
  uFunctions_aux in '..\..\..\comun\units\uFunctions_aux.pas',
  uLoading in '..\..\..\comun\units\uLoading.pas',
  easy.services.config in '..\src\admin\view\config\services\easy.services.config.pas' {easyServicesConfig: TDataModule},
  IdeaL.Lib.Utils in '..\..\..\comun\units\IdeaL.Lib.Utils.pas',
  IdeaL.Lib.PDFViewer in '..\..\..\comun\units\IdeaL.Lib.PDFViewer.pas',
  IdeaL.Lib.Android.Permissions in '..\..\..\comun\units\IdeaL.Lib.Android.Permissions.pas',
  easy.poupei.lancamento.pesq in '..\src\financeiro\view\lancamento\easy.poupei.lancamento.pesq.pas' {easyPoupeiLancamentoPesq};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TeasyPoupeiLogin, easyPoupeiLogin);
  Application.CreateForm(TeasyPoupeiLancamentoPesq, easyPoupeiLancamentoPesq);
  Application.Run;
end.
