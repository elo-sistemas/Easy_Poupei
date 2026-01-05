unit easy.poupei.senha;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Edit,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts,
  easy.services.login, uFancyDialog;

type
  TeasyPoupeiSenha = class(TForm)
    lytTop: TLayout;
    lblTitulo: TLabel;
    imgFechar: TImage;
    imgSalvar: TImage;
    lytSenha: TLayout;
    edtSenha1: TEdit;
    edtSenha2: TEdit;
    edtemail: TEdit;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgFecharClick(Sender: TObject);
    procedure imgSalvarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FidUsuario: integer;
    FServiceUsuario: TeasyServicesLogin;
    FServiceUsuarioAux: TeasyServicesLogin;
    fancy : TFancyDialog;

    procedure prc_GravarAlterar;
    procedure prc_TerminateSenha(Sender: TObject);

    { Private declarations }

  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
  end;

var
  easyPoupeiSenha: TeasyPoupeiSenha;

implementation

uses
  uFunctions, uLoading;

{$R *.fmx}

procedure TeasyPoupeiSenha.FormClose(Sender: TObject; var Action: TCloseAction);
begin
   Action := TCloseAction.caFree;
   fancy.DisposeOf;
   easyPoupeiSenha := nil;

end;

procedure TeasyPoupeiSenha.FormCreate(Sender: TObject);
begin
   fancy := TFancyDialog.Create(easyPoupeiSenha);

end;

procedure TeasyPoupeiSenha.imgFecharClick(Sender: TObject);
begin
   Close;
end;

procedure TeasyPoupeiSenha.imgSalvarClick(Sender: TObject);
begin
   {$region  'dados'}
   if (Not(TFunctions.VerficarGravacaoAux(edtSenha1.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Nova Senha é de preenchimento obrigatório. Verifique', 'OK');
      edtSenha1.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacaoAux(edtSenha2.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Confirmar nova senha é de preenchimento obrigatório. Verifique', 'OK');
      edtSenha2.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacaoAux(edtEmail.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Email é de preenchimento obrigatório. Verifique', 'OK');
      edtEmail.SetFocus;
      Exit;
   end;

   if edtSenha1.Text <> edtSenha2.Text then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'As senhas não conferem. Verifique', 'OK');
      exit;
   end;

   TLoading.Show(easyPoupeiSenha);

   TLoading.ExecuteThread(procedure
   begin
      prc_GravarAlterar;

   end, prc_TerminateSenha);
  {$endregion}

end;

procedure TeasyPoupeiSenha.prc_GravarAlterar;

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

      FServiceUsuario.mtCadastro.FieldByName('nome').AsString            := FServiceUsuarioAux.mtPesquisa.FieldByName('nome').AsString;
      FServiceUsuario.mtCadastro.FieldByName('login').AsString           := FServiceUsuarioAux.mtPesquisa.FieldByName('login').AsString;
      FServiceUsuario.mtCadastro.FieldByName('senha').AsString           := Trim(edtSenha1.Text);
      FServiceUsuario.mtCadastro.FieldByName('confirmar_senha').AsString := Trim(edtSenha2.Text);
      FServiceUsuario.mtCadastro.FieldByName('status').AsInteger         := 0;
      FServiceUsuario.mtCadastro.FieldByName('email').AsString           := Trim(edtEmail.Text);
      FServiceUsuario.mtCadastro.FieldByName('id').AsString              := FServiceUsuarioAux.mtPesquisa.FieldByName('id').AsString;
      FServiceUsuario.prc_Gravar(1); //verbo PUT

   finally
      FreeAndNil (FServiceUsuario);
      FreeAndNil (FServiceUsuarioAux);

   end;
   {$endregion'}

end;

procedure TeasyPoupeiSenha.prc_TerminateSenha(Sender: TObject);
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
