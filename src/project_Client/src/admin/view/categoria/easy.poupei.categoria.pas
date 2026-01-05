unit easy.poupei.categoria;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Edit,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts,
  easy.services.categoria, FMX.DialogService, uFancyDialog, FMX.Ani;

type
  TExecuteOnClose = procedure of object;

  TeasyPoupeiCategoria = class(TForm)
    lytCategoria: TLayout;
    lblTitulo: TLabel;
    imgFechar: TImage;
    imgSalvar: TImage;
    lytControle: TLayout;
    edtDescricao: TEdit;
    lytExcluir: TLayout;
    imgDelete: TImage;
    edtID: TEdit;
    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgSalvarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure imgDeleteClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);

  private
    FExecuteOnClose: TExecuteOnClose;
    FServiceCategoria: TeasyServicesCategoria;
    FidUsuario: integer;
    Fid_categoria: integer;
    fancy : TFancyDialog;

    { Private declarations }
    procedure prc_TerminateGravar(Sender: TObject);
    procedure prc_GravarAlterar;
    procedure prc_ListarCategoriaID(id_categoria: Integer);
    procedure prc_TerminateListarCategoriaID(Sender: TObject);
    procedure prc_ExcluirCategoria(Sender: TObject);

  public
    { Public declarations }
    property ExecuteOnClose: TExecuteOnClose read FExecuteOnClose write FExecuteOnClose;
    property idUsuario: integer read FidUsuario write FidUsuario;
    property id_categoria: integer read Fid_categoria write Fid_categoria;

  end;

var
  easyPoupeiCategoria: TeasyPoupeiCategoria;

implementation

uses
  uFunctions,
  uLoading;

{$R *.fmx}

procedure TeasyPoupeiCategoria.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
   Action := TCloseAction.caFree;
   fancy.DisposeOf;
   easyPoupeiCategoria := nil;

end;

procedure TeasyPoupeiCategoria.FormCreate(Sender: TObject);
begin
   fancy := TFancyDialog.Create(easyPoupeiCategoria);

end;

procedure TeasyPoupeiCategoria.FormShow(Sender: TObject);
begin
   if id_categoria > 0 then
   begin
      imgDelete.Visible := True;
      lblTitulo.Text    := 'Editar Categoria';
      prc_ListarCategoriaID(id_categoria)
   end;

end;

procedure TeasyPoupeiCategoria.imgDeleteClick(Sender: TObject);
begin
   {$region 'imgDeleteClick'}
   fancy.Show(TIconDialog.Question, 'Confirmação', 'Confrirma exclusão do registro?',
               'Sim', prc_ExcluirCategoria, 'Não');
   {$endregion'}

end;

procedure TeasyPoupeiCategoria.imgFecharClick(Sender: TObject);
begin
   Close;
end;

procedure TeasyPoupeiCategoria.imgSalvarClick(Sender: TObject);
begin
   {$region  'dados'}
   if (Not(TFunctions.VerficarGravacaoAux(edtDescricao.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Descricao é de preenchimento obrigatório. Verifique', 'OK');
      edtDescricao.SetFocus;
      Exit;
   end;

   TLoading.Show(easyPoupeiCategoria);

   TLoading.ExecuteThread(procedure
   begin
      prc_GravarAlterar;

   end, prc_TerminateGravar);
  {$endregion}

end;

procedure TeasyPoupeiCategoria.prc_ExcluirCategoria(Sender: TObject);
begin
   {$region  'prc_ExcluirCategoria'}
   TLoading.Show(easyPoupeiCategoria);

   TLoading.ExecuteThread(procedure
   begin
      FServiceCategoria := TeasyServicesCategoria.Create(Self);
      try
         FServiceCategoria.prc_Excluir(id_categoria.ToString);
      finally
         FreeAndNil (FServiceCategoria);
      end;

   end, prc_TerminateGravar);
   {$endregion}

end;

procedure TeasyPoupeiCategoria.prc_GravarAlterar;
begin
   {$region  'prc_GravarAlterar'}
   FServiceCategoria := TeasyServicesCategoria.Create(Self);
   try
      FServiceCategoria.mtCadastro.Open;
      FServiceCategoria.mtCadastro.Edit;
      FServiceCategoria.mtCadastro.FieldByName('descricao').AsString   := Trim(edtDescricao.Text);
      FServiceCategoria.mtCadastro.FieldByName('id_usuario').AsInteger := idUsuario;

      if (edtID.Text = EmptyStr) or
         (edtID.Text = '0') then
      begin
         FServiceCategoria.prc_Gravar(0);
         edtID.Text := FServiceCategoria.mtCadastroid.AsString;
      end

      else
      begin
         FServiceCategoria.mtCadastroid.AsString := edtID.Text;
         FServiceCategoria.prc_Gravar(1); //verbo PUT
      end;

   finally
      FreeAndNil (FServiceCategoria);

   end;
   {$endregion'}

end;

procedure TeasyPoupeiCategoria.prc_ListarCategoriaID(id_categoria: Integer);
begin
   {$region  'prc_ListarCategoriaID'}
   FServiceCategoria := TeasyServicesCategoria.Create(Self);

   TLoading.Show(easyPoupeiCategoria);

   TLoading.ExecuteThread(procedure
   begin
      FServiceCategoria.Request
         .AddParam('id_usuario', idUsuario.ToString);

      FServiceCategoria.Request
         .AddParam('id_categoria', id_categoria.ToString);

      FServiceCategoria.ListarRegistro;
   end, prc_TerminateListarCategoriaID);
   {$endregion}

end;

procedure TeasyPoupeiCategoria.prc_TerminateGravar(Sender: TObject);
begin
   TLoading.Hide;

   // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   if Assigned(ExecuteOnClose) then
      ExecuteOnClose;

  Close;

end;

procedure TeasyPoupeiCategoria.prc_TerminateListarCategoriaID(Sender: TObject);
begin
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   edtID.Text        := id_categoria.ToString;
   edtDescricao.Text := FServiceCategoria.mtPesquisa.FieldByName('descricao').AsString;

end;

end.
