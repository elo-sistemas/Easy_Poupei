unit easy.poupei.config;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Objects,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts, uFancyDialog,
  easy.services.config;

type
  TEasyPoupeiFormConfig = class(TForm)
    lytConfig: TLayout;
    Label7: TLabel;
    imgFechar: TImage;
    rectMenuSenha: TRectangle;
    imgSenha: TImage;
    Label4: TLabel;
    imgEditarSenha: TImage;
    rectMenuCategoria: TRectangle;
    imgCategoria: TImage;
    Label5: TLabel;
    imgEditarCategoria: TImage;
    rectMenuSair: TRectangle;
    imgSair: TImage;
    Label2: TLabel;
    imgLogout: TImage;
    rectMenuAssinatura: TRectangle;
    imgAssinatura: TImage;
    Label3: TLabel;
    imgAssinar: TImage;
    recBiometria: TRectangle;
    imgBiometriz: TImage;
    lblBio: TLabel;
    Image2: TImage;
    SwitchBio: TSwitch;

    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure rectMenuSairClick(Sender: TObject);
    procedure rectMenuCategoriaClick(Sender: TObject);
    procedure rectMenuSenhaClick(Sender: TObject);
    procedure rectMenuAssinaturaClick(Sender: TObject);
    procedure SwitchBioClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FidUsuario: integer;
    fancy : TFancyDialog;
    FServiceConfig: TeasyServicesConfig;
    FID: integer;

    procedure prc_HbilitarBiometria(Sender: TObject);
    procedure prc_GravarAlterar;
    procedure prc_ListarRegistro;
    procedure prc_TerminateListarRegistro(Sender: TOBject);


    { Private declarations }
  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
    property ID: integer read FID write FID;
  end;

var
  EasyPoupeiFormConfig: TEasyPoupeiFormConfig;

implementation

uses
  easy.poupei.form.principal,
  easy.poupei.login,
  easy.poupei.categoria.pesq,
  easy.poupei.senha,
  easy.poupei.assinatura,
  uLoading,
  IdeaL.Lib.Utils;

{$R *.fmx}


procedure TEasyPoupeiFormConfig.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := TCloseAction.caFree;
  fancy.DisposeOf;
  EasyPoupeiFormConfig := nil;

end;

procedure TEasyPoupeiFormConfig.FormCreate(Sender: TObject);
begin
   fancy := TFancyDialog.Create(EasyPoupeiFormConfig);

end;

procedure TEasyPoupeiFormConfig.FormShow(Sender: TObject);
begin
   prc_ListarRegistro;

end;

procedure TEasyPoupeiFormConfig.imgFecharClick(Sender: TObject);
begin
  Close;

end;

procedure TEasyPoupeiFormConfig.prc_GravarAlterar;
begin
   {$region  'prc_GravarAlterar'}
   FServiceConfig := TeasyServicesConfig.Create(nil);
   try
      FServiceConfig.mtCadastro.Open;
      FServiceConfig.mtCadastro.Edit;
      FServiceConfig.mtCadastro.FieldByName('id_usuario').AsInteger := idUsuario;
      FServiceConfig.mtCadastro.FieldByName('id').AsInteger         := ID;
      FServiceConfig.mtCadastro.FieldByName('id_serial').AsString   := TUtils.GetDeviceId;

      if (ID  = 0) then
      begin
         FServiceConfig.mtCadastro.FieldByName('biometria').AsInteger := 1;
         FServiceConfig.prc_Gravar(0);
      end

      else
      begin
         FServiceConfig.mtCadastro.FieldByName('biometria').AsInteger := 0;
         if ( (SwitchBio.IsChecked) and (FServiceConfig.mtCadastro.FieldByName('biometria').AsInteger = 0) ) then
            FServiceConfig.mtCadastro.FieldByName('biometria').AsInteger := 1;

         FServiceConfig.prc_Gravar(1);

      end;

   finally
      FreeAndNil (FServiceConfig);

   end;
   {$endregion'}

end;

procedure TEasyPoupeiFormConfig.prc_HbilitarBiometria(Sender: TObject);

begin
   prc_GravarAlterar;

end;

procedure TEasyPoupeiFormConfig.prc_ListarRegistro;
begin
   {$region  'prc_ListarRegistro'}
   FServiceConfig := TeasyServicesConfig.Create(nil);

   TLoading.Show(EasyPoupeiFormConfig);

   TLoading.ExecuteThread(procedure
   begin
      FServiceConfig.Request
         .AddParam('id_usuario', idUsuario.ToString);

      FServiceConfig.ListarRegistro;

   end, prc_TerminateListarRegistro);
   {$endregion}

end;

procedure TEasyPoupeiFormConfig.prc_TerminateListarRegistro(Sender: TOBject);
begin
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   SwitchBio.IsChecked := FServiceConfig.mtPesquisa.FieldByName('biometria').AsInteger = 1;
   ID                  := FServiceConfig.mtPesquisa.FieldByName('id').AsInteger;


end;

procedure TEasyPoupeiFormConfig.rectMenuAssinaturaClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiAssinatura) then
      Application.CreateForm(TeasyPoupeiAssinatura, easyPoupeiAssinatura);

   easyPoupeiAssinatura.idUsuario := idUsuario;

  easyPoupeiAssinatura.Show;

end;

procedure TEasyPoupeiFormConfig.rectMenuCategoriaClick(Sender: TObject);
begin
   if (NOT (Assigned(easyPoupeiCategoriaPesq)) ) then
      Application.CreateForm(TeasyPoupeiCategoriaPesq, easyPoupeiCategoriaPesq);

   easyPoupeiCategoriaPesq.idUsuario := idUsuario;
   easyPoupeiCategoriaPesq.Show;

end;

procedure TEasyPoupeiFormConfig.rectMenuSairClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiLogin) then
      Application.CreateForm(TeasyPoupeiLogin, easyPoupeiLogin);

   Application.MainForm := easyPoupeiLogin;
   easyPoupeiLogin.Show;

   easyPoupeiFormPrincipal.Close;
   EasyPoupeiFormConfig.Close;

end;

procedure TEasyPoupeiFormConfig.rectMenuSenhaClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiSenha) then
      Application.CreateForm(TeasyPoupeiSenha, easyPoupeiSenha);

      easyPoupeiSenha.idUsuario := idUsuario;

   easyPoupeiSenha.Show;
end;

procedure TEasyPoupeiFormConfig.SwitchBioClick(Sender: TObject);
var
   LMensagem: String;
begin
   LMensagem := EmptyStr;
   LMensagem := 'Confrirma login através de biometria?';
   if (Not(SwitchBio.IsChecked) ) then
      LMensagem := 'Confrirma retirar login através de biometria?';

   {$region 'SwitchBioClick'}
   fancy.Show(TIconDialog.Question, 'Confirmação', LMensagem,
               'Sim', prc_HbilitarBiometria, 'Não');
   {$endregion'}

end;

end.
