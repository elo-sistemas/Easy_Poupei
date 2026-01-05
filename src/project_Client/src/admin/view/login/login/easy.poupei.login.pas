unit easy.poupei.login;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Edit,
  FMX.StdCtrls, FMX.Objects, FMX.Controls.Presentation, FMX.Layouts, uFancyDialog,
  FMX.TabControl, easy.services.login, FMX.Ani, FMX.Effects,
  easy.services.config, FMX.BiometricAuth;

type
  TeasyPoupeiLogin = class(TForm)
    TabControl: TTabControl;
    TabBoasVindas: TTabItem;
    lytBoasVindas: TLayout;
    imgLogo: TImage;
    Label1: TLabel;
    rectAcessarLogin: TRectangle;
    btnAcessarLogin: TSpeedButton;
    recCriarNovaConta: TRectangle;
    btnCriarNovaConta: TSpeedButton;
    TabLogin: TTabItem;
    Layout2: TLayout;
    Image2: TImage;
    Label2: TLabel;
    Rectangle2: TRectangle;
    btnLogin: TSpeedButton;
    edtEmail: TEdit;
    edtSenha: TEdit;
    lblNovaConta: TLabel;
    TabNovaConta: TTabItem;
    lytCriarConta: TLayout;
    imgCriarConta: TImage;
    Label4: TLabel;
    recCriarConta: TRectangle;
    btnCriarConta: TSpeedButton;
    edtNome: TEdit;
    EdtContaSenha: TEdit;
    EdtContaSenha2: TEdit;
    Label5: TLabel;
    edtID: TEdit;
    edtContaEmail: TEdit;
    VScroll: TVertScrollBox;
    ckbAjuda: TCheckBox;
    lytAjuda: TLayout;
    OpenDialog1: TOpenDialog;
    BiometricAuth: TBiometricAuth;
    procedure btnAcessarLoginClick(Sender: TObject);
    procedure btnCriarNovaContaClick(Sender: TObject);
    procedure lblNovaContaClick(Sender: TObject);
    procedure Label5Click(Sender: TObject);
    procedure btnCriarContaClick(Sender: TObject);
    procedure FormVirtualKeyboardHidden(Sender: TObject;
      KeyboardVisible: Boolean; const Bounds: TRect);
    procedure edtNomeEnter(Sender: TObject);
    procedure btnLoginClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ckbAjudaTap(Sender: TObject; const Point: TPointF);
    procedure ckbAjudaClick(Sender: TObject);
    procedure BiometricAuthAuthenticateSuccess(Sender: TObject);
  private
    { Private declarations }
    FServiceUsuario: TeasyServicesLogin;
    FServiceConfig: TeasyServicesConfig;
    foco : TControl;
    FidUsu: string;
    fancy : TFancyDialog;

    procedure prc_GravarAlterar;
    procedure prc_TerminateLogin(Sender: TObject);
    procedure prc_Ajustar_Scroll();
    procedure prc_NavegarAbas(pag: Integer);
    procedure prc_OpenMainForm;
    procedure prc_AcessoBiometria;
    procedure prc_OpenPdf;

  public
    { Public declarations }
    property idUsu: string read FidUsu write FidUsu;
  end;


var
  easyPoupeiLogin: TeasyPoupeiLogin;

implementation

uses
  {$IFDEF ANDROID}
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.provider,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Net,
  Androidapi.JNI.App,
  AndroidAPI.jNI.OS,
  Androidapi.JNIBridge,
  FMX.Helpers.Android,
  Androidapi.Helpers,
  FMX.Platform.Android,
  {$ENDIF}

  uLoading,
  DAO.Connection,
  uFunctions,
  easy.poupei.form.principal,
  System.IOUtils,
  IdeaL.Lib.Utils,
  IdeaL.Lib.PDFViewer,
  IdeaL.Lib.Android.Permissions;

{$R *.fmx}


procedure TeasyPoupeiLogin.BiometricAuthAuthenticateSuccess(Sender: TObject);
begin
   prc_OpenMainForm;

end;

procedure TeasyPoupeiLogin.btnAcessarLoginClick(Sender: TObject);
begin
   prc_NavegarAbas(1);

end;

procedure TeasyPoupeiLogin.btnCriarContaClick(Sender: TObject);
begin
   {$region  'dados'}
   if (Not(TFunctions.VerficarGravacaoAux(edtNome.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Nome é de preenchimento obrigatório. Verifique', 'OK');
      edtNome.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacaoAux(edtContaEmail.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Email é de preenchimento obrigatório. Verifique', 'OK');
      edtContaEmail.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacaoAux(EdtContaSenha.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Senha é de preenchimento obrigatório. Verifique', 'OK');
      EdtContaSenha.SetFocus;
      Exit;
   end;


   if (Not(TFunctions.VerficarGravacaoAux(EdtContaSenha2.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Confirme sua senha é de preenchimento obrigatório. Verifique', 'OK');
      EdtContaSenha2.SetFocus;
      Exit;
   end;

   if EdtContaSenha.Text <> EdtContaSenha2.Text then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'As senhas não conferem. Verifique', 'OK');
      exit;
   end;

   TLoading.Show(easyPoupeiLogin);

   TLoading.ExecuteThread(procedure
   begin
      prc_GravarAlterar;

   end, prc_TerminateLogin);
  {$endregion}

end;

procedure TeasyPoupeiLogin.btnCriarNovaContaClick(Sender: TObject);
begin
   prc_NavegarAbas(2);

end;

procedure TeasyPoupeiLogin.btnLoginClick(Sender: TObject);

begin
   {$region 'login'}
   if ( (edtEmail.Text <> EmptyStr) and (edtSenha.Text <> EmptyStr) ) then
   begin
      if (Not(TFunctions.VerficarGravacaoAux(edtEmail.Text)) ) then
      begin
         fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Digite seu email é de preenchimento obrigatório. Verifique', 'OK');
         edtEmail.SetFocus;
         Exit;
      end;

      if (Not(TFunctions.VerficarGravacaoAux(edtSenha.Text)) ) then
      begin
         fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Digite sua senha é de preenchimento obrigatório. Verifique', 'OK');
         edtSenha.SetFocus;
         Exit;
      end;

      TLoading.Show(easyPoupeiLogin);

      TLoading.ExecuteThread(procedure
      begin
         FServiceUsuario := TeasyServicesLogin.Create(Self);

         try
            FServiceUsuario.prc_Login(edtEmail.Text, edtSenha.Text);
            FServiceUsuario.RetornaIDUsuario(edtEmail.Text, FidUsu);

         finally
            FreeAndNil (FServiceUsuario);

         end;

      end, prc_TerminateLogin);

   end;

   {

   else
   if BiometricAuth.IsSupported and BiometricAuth.CanAuthenticate then
      prc_AcessoBiometria;
      }
  {$endregion}

end;

procedure TeasyPoupeiLogin.ckbAjudaClick(Sender: TObject);
begin

   {$IFDEF MSWINDOWS}
   if Assigned(TControl(Sender).OnTap) then
      TControl(Sender).OnTap(Sender, TPoint.Create(0, 0));
   {$ENDIF}

end;

procedure TeasyPoupeiLogin.ckbAjudaTap(Sender: TObject; const Point: TPointF);
begin
   if (Not(ckbAjuda.IsChecked) ) then
   begin
      FServiceUsuario := TeasyServicesLogin.Create(nil);
      FServiceUsuario.GetFile;
      prc_OpenPdf;

   end;

end;

procedure TeasyPoupeiLogin.edtNomeEnter(Sender: TObject);
begin
   foco := TControl(TEdit(sender).Parent);
   prc_Ajustar_Scroll();

end;

procedure TeasyPoupeiLogin.FormClose(Sender: TObject; var Action: TCloseAction);
begin
   fancy.DisposeOf;

end;

procedure TeasyPoupeiLogin.FormCreate(Sender: TObject);
begin
   fancy := TFancyDialog.Create(easyPoupeiLogin);

end;

procedure TeasyPoupeiLogin.FormVirtualKeyboardHidden(Sender: TObject;
  KeyboardVisible: Boolean; const Bounds: TRect);
begin
   VScroll.Margins.Bottom := 0;

end;

procedure TeasyPoupeiLogin.Label5Click(Sender: TObject);
begin
   prc_NavegarAbas(1);

end;

procedure TeasyPoupeiLogin.lblNovaContaClick(Sender: TObject);
begin
   prc_NavegarAbas(2);

end;


procedure TeasyPoupeiLogin.prc_NavegarAbas(pag: Integer);
begin
   tabControl.GotoVisibleTab(pag, TTabTransition.None);
end;

procedure TeasyPoupeiLogin.prc_OpenMainForm;
begin
   {$region 'prc_OpenMainForm'}
   if (NOT (Assigned(easyPoupeiFormPrincipal)) ) then
      Application.CreateForm(TeasyPoupeiFormPrincipal, easyPoupeiFormPrincipal);

   easyPoupeiFormPrincipal.idUsuario := FidUsu.ToInteger;
   edtEmail.Text                     := EmptyStr;
   edtSenha.Text                     := EmptyStr;
   edtNome.Text                      := EmptyStr;
   edtContaEmail.Text                := EmptyStr;
   EdtContaSenha.Text                := EmptyStr;
   EdtContaSenha2.Text               := EmptyStr;

   easyPoupeiFormPrincipal.Show;
   {$endregion}

end;

procedure TeasyPoupeiLogin.prc_OpenPdf;

var
   LarqLocal: String;
   {$IFDEF ANDROID}
   IntentJ : JIntent;
   JArq : JFile;
   {$ENDIF}

begin
   {$region 'prc_OpenPdf'}

   {$IFDEF MSWINDOWS}
      LarqLocal := GetCurrentDir + '\leiame.pdf';
   {$ELSE}
      LarqLocal := TPath.Combine(TPath.GetDownloadsPath, 'leiame.pdf');
   {$ENDIF}

   if (Not(FileExists(LarqLocal)) ) then
      ShowMessage('Arquivo não encontrado: ' + LarqLocal)
   else
   begin
      {$IFDEF ANDROID}
        JArq := TJFile.JavaClass.init(StringToJString(LarqLocal));
        IntentJ := TJIntent.JavaClass.init(TJIntent.JavaClass.ACTION_VIEW);
        IntentJ.setDataAndType(TAndroidHelper.JFileToJURI(JArq), StringToJString('application/pdf'));
        IntentJ.setFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
        TAndroidHelper.Activity.startActivity(IntentJ);
      {$ELSE}

         TPDFViewer.OpenPdf(LarqLocal);
      {$ENDIF}

   end;
   {$endregion}

end;

procedure TeasyPoupeiLogin.prc_AcessoBiometria;

begin
    {$region 'prc_AcessoBiometria'}
   FServiceConfig  := TeasyServicesConfig.Create(nil);
   try
      FServiceConfig.Request
        .AddParam('id_serial', TUtils.GetDeviceId);
      FServiceConfig.ListarRegistro;

      if (FServiceConfig.mtPesquisa.FieldByName('biometria').AsInteger = 1) then
      begin
         FidUsu := FServiceConfig.mtPesquisa.FieldByName('id_usuario').AsString;
         BiometricAuth.GetBiometricAvailability;
         BiometricAuth.Authenticate;
      end

      else
      begin
         fancy.Show(TIconDialog.Warning, 'Aviso', 'Você não possui uma conta. Vou te redirecionar. Obrigado', 'OK');
         prc_NavegarAbas(2);

      end;

   finally
      FServiceConfig.DisposeOf;

   end;
   {$endregion'}

end;

procedure TeasyPoupeiLogin.prc_Ajustar_Scroll;
begin
   easyPoupeiLogin.VScroll.Margins.Bottom := 250;
   easyPoupeiLogin.VScroll.ViewportPosition := PointF(VScroll.ViewportPosition.X,
                                                      TControl(foco).Position.Y - 90);
end;

procedure TeasyPoupeiLogin.prc_GravarAlterar;
begin
   {$region  'prc_GravarAlterar'}
   FServiceUsuario := TeasyServicesLogin.Create(Self);
   try
      FServiceUsuario.mtCadastro.Open;
      FServiceUsuario.mtCadastro.Edit;
      FServiceUsuario.mtCadastro.FieldByName('nome').AsString            := Trim(edtNome.Text);
      FServiceUsuario.mtCadastro.FieldByName('login').AsString           := 'TESTE';
      FServiceUsuario.mtCadastro.FieldByName('senha').AsString           := Trim(EdtContaSenha.Text);
      FServiceUsuario.mtCadastro.FieldByName('confirmar_senha').AsString := Trim(EdtContaSenha2.Text);
      FServiceUsuario.mtCadastro.FieldByName('email').AsString           := Trim(EdtContaEmail.Text);

      if (edtID.Text = EmptyStr) then
      begin
         FServiceUsuario.prc_Gravar(0);
         edtID.Text := FServiceUsuario.mtCadastroid.AsString;
      end

      else
      begin
         FServiceUsuario.mtCadastroid.AsString := edtID.Text;
         FServiceUsuario.prc_Gravar(1); //verbo PUT
      end;
      FServiceUsuario.RetornaIDUsuario(EdtContaEmail.Text, FidUsu);

   finally
      FreeAndNil (FServiceUsuario);

   end;
   {$endregion'}

end;

procedure TeasyPoupeiLogin.prc_TerminateLogin(Sender: TObject);
begin
  TLoading.Hide;

  // Se deu erro na thread
  if Assigned(TThread(Sender).FatalException) then
  begin
    showmessage(Exception(TThread(sender).FatalException).Message);
    exit;
  end;
  prc_OpenMainForm;


end;

end.
