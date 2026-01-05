unit easy.poupei.assinatura;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Objects,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts, FMX.WebBrowser,
  FMX.TabControl, easy.services.login;

type
  TeasyPoupeiAssinatura = class(TForm)
    lytTopo: TLayout;
    Label7: TLabel;
    imgFechar: TImage;
    TabControl: TTabControl;
    TabAssinar: TTabItem;
    lytAssinar: TLayout;
    imgAssinar: TImage;
    Label2: TLabel;
    recAssinar: TRectangle;
    btnAssinar: TSpeedButton;
    TabCancelar: TTabItem;
    lytCancelar: TLayout;
    imgCancelar: TImage;
    lblAssinaturaValor: TLabel;
    recCancelar: TRectangle;
    btnCancelar: TSpeedButton;
    lblAssinaturaProxCobr: TLabel;
    TabCancelado: TTabItem;
    lytCancelado: TLayout;
    imgCancelado: TImage;
    lblCanceladoValor: TLabel;
    recCancelado: TRectangle;
    Label1: TLabel;
    lblCanceladoData: TLabel;
    TabNavegador: TTabItem;
    WebBrowser: TWebBrowser;
    TabSucesso: TTabItem;
    Layout5: TLayout;
    Image4: TImage;
    lblMsg: TLabel;
    Rectangle4: TRectangle;
    btnSucesso: TSpeedButton;
    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FidUsuario: integer;
    { Private declarations }
    FServiceUsuario: TeasyServicesLogin;
    FServiceUsuarioAux: TeasyServicesLogin;

    procedure prc_GravarAlterar;
    procedure prc_TerminateSenha(Sender: TObject);
    procedure prc_CarregarDadosPerfil;
    procedure prc_TerminateDadosPerfil(Sender: TObject);


  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
  end;

var
  easyPoupeiAssinatura: TeasyPoupeiAssinatura;

implementation

uses
  uLoading, uFunctions_Aux;

{$R *.fmx}

procedure TeasyPoupeiAssinatura.btnCancelarClick(Sender: TObject);
begin
   TLoading.Show(easyPoupeiAssinatura);

   TLoading.ExecuteThread(procedure
   begin
      prc_GravarAlterar;

   end, prc_TerminateSenha);

end;

procedure TeasyPoupeiAssinatura.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
   Action := TCloseAction.caFree;
   easyPoupeiAssinatura := nil;

end;

procedure TeasyPoupeiAssinatura.FormShow(Sender: TObject);
begin
   prc_CarregarDadosPerfil;
end;

procedure TeasyPoupeiAssinatura.imgFecharClick(Sender: TObject);
begin
   Close;

end;

procedure TeasyPoupeiAssinatura.prc_CarregarDadosPerfil;
begin
   FServiceUsuarioAux := TeasyServicesLogin.Create(Self);
   TLoading.Show(easyPoupeiAssinatura);

   TLoading.ExecuteThread(procedure
   begin
      FServiceUsuarioAux.mtPesquisa.Open;
      FServiceUsuarioAux.mtPesquisa.Edit;

      FServiceUsuarioAux.Request
         .AddParam('id', idUsuario.ToString);
      FServiceUsuarioAux.ListarRegistro;
   end, prc_TerminateDadosPerfil);

end;

procedure TeasyPoupeiAssinatura.prc_GravarAlterar;
begin
   {$region  'prc_GravarAlterar'}
   FServiceUsuario    := TeasyServicesLogin.Create(Self);
   FServiceUsuarioAux := TeasyServicesLogin.Create(Self);

   try
      FServiceUsuario.mtCadastro.Open;
      FServiceUsuario.mtCadastro.Edit;

      FServiceUsuarioAux.mtPesquisa.Open;
      FServiceUsuarioAux.mtPesquisa.Edit;

      FServiceUsuarioAux.Request
         .AddParam('id', idUsuario.ToString);
      FServiceUsuarioAux.ListarRegistro;

      FServiceUsuario.mtCadastro.FieldByName('nome').AsString    := FServiceUsuarioAux.mtPesquisa.FieldByName('nome').AsString;
      FServiceUsuario.mtCadastro.FieldByName('login').AsString   := FServiceUsuarioAux.mtPesquisa.FieldByName('login').AsString;
      FServiceUsuario.mtCadastro.FieldByName('email').AsString   := FServiceUsuarioAux.mtPesquisa.FieldByName('email').AsString;
      FServiceUsuario.mtCadastro.FieldByName('id').AsString      := FServiceUsuarioAux.mtPesquisa.FieldByName('id').AsString;
      FServiceUsuario.prc_Gravar(1); //verbo PUT

   finally
      FreeAndNil (FServiceUsuario);
      FreeAndNil (FServiceUsuarioAux);

   end;
   {$endregion'}

end;

procedure TeasyPoupeiAssinatura.prc_TerminateDadosPerfil(Sender: TObject);

begin
   {$region 'prc_TerminateDadosPerfil'}
   TLoading.Hide;

   // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   btnAssinar.Text := 'QUERO ASSINAR';
   lblAssinaturaValor.Text := 'Valor Assinatura: 9.90';

   if (FServiceUsuarioAux.mtPesquisa.FieldByName('status').AsString = '2') then
      lblAssinaturaProxCobr.Text := 'Próx. Cobrança: ' +
                   UTCtoShortDateBR(FServiceUsuarioAux.mtPesquisa.FieldByName('data_cadastro').AsString)
   else
      lblAssinaturaProxCobr.Text := 'Próx. Cobrança: ' +
                   DateToStr(incMonth(FServiceUsuarioAux.mtPesquisa.FieldByName('data_cadastro').AsDateTime) );


   lblCanceladoValor.Text := 'Valor Assinatura: 9.90';
   lblCanceladoData.Text := 'Acesso até: ' +
                  UTCtoShortDateBR(FServiceUsuarioAux.mtPesquisa.FieldByName('data_cancelamento').AsString);

   // Decide qual aba abrir...

   if ( (FServiceUsuarioAux.mtPesquisa.FieldByName('data_cadastro').AsDateTime > Date) and
        (FServiceUsuarioAux.mtPesquisa.FieldByName('status').AsString = '2') ) then
        TabControl.ActiveTab := TabAssinar

   else
   if (FServiceUsuarioAux.mtPesquisa.FieldByName('data_cancelamento').AsString <> EmptyStr) then
   begin
   if ( ((FServiceUsuarioAux.mtPesquisa.FieldByName('data_cancelamento').AsString) <
        DateToStr(Date)) And (FServiceUsuarioAux.mtPesquisa.FieldByName('status').AsString = '1') ) then
        TabControl.ActiveTab := TabAssinar
   end

   else
   if ( (FServiceUsuarioAux.mtPesquisa.FieldByName('status').AsString = '0') or
        (FServiceUsuarioAux.mtPesquisa.FieldByName('status').AsString = '2') ) then
      TabControl.ActiveTab := TabCancelar
   else
      TabControl.ActiveTab := TabCancelado;
   {$endregion'}

end;


procedure TeasyPoupeiAssinatura.prc_TerminateSenha(Sender: TObject);
begin
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   close;
end;

end.
