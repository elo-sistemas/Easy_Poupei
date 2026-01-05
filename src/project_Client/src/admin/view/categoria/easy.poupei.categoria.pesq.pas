unit easy.poupei.categoria.pesq;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Objects,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts, FMX.ListView.Types,
  FMX.ListView.Appearances, FMX.ListView.Adapters.Base, FMX.ListView,
  uLoading, easy.services.categoria, FMX.Ani;

type
  TeasyPoupeiCategoriaPesq = class(TForm)
    Layout1: TLayout;
    Label7: TLabel;
    imgFechar: TImage;
    imgAdd: TImage;
    lvCategoria: TListView;
    procedure FormShow(Sender: TObject);
    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgAddClick(Sender: TObject);
    procedure lvCategoriaItemClick(const Sender: TObject;
      const AItem: TListViewItem);
  private
    FServiceCategoria: TeasyServicesCategoria;
    FidUsuario: integer;

    procedure AddCategoriaLv(id_categoria: integer; descricao: string);
    procedure ListarCategorias;
    procedure TerminateCategorias(Sender: TObject);
    { Private declarations }

  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
  end;

var
  easyPoupeiCategoriaPesq: TeasyPoupeiCategoriaPesq;

implementation

{$R *.fmx}

uses easy.poupei.categoria;

procedure TeasyPoupeiCategoriaPesq.AddCategoriaLv(id_categoria: integer;
                                       descricao: string);
var
   Litem: TListViewItem;
begin
  Litem        := lvCategoria.Items.Add;
  Litem.Height := 50;
  Litem.Tag    := id_categoria;
  Litem.Text   := descricao;
end;

procedure TeasyPoupeiCategoriaPesq.TerminateCategorias(Sender: TObject);
begin
   {$region 'TerminateCategorias'}
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

  while (NOT (FServiceCategoria.mtPesquisa.Eof)) do
  begin
    AddCategoriaLv(FServiceCategoria.mtPesquisa.FieldByName('id').AsInteger,
                   FServiceCategoria.mtPesquisa.FieldByName('descricao').AsString);

    FServiceCategoria.mtPesquisa.Next;
  end;
  {$endregion'}

end;

procedure TeasyPoupeiCategoriaPesq.ListarCategorias;
begin
   {$region 'ListarCategorias'}
   try
      lvCategoria.Items.Clear;
      TLoading.Show(easyPoupeiCategoriaPesq);

      TLoading.ExecuteThread(procedure
      begin
         FServiceCategoria.Request
           .AddParam('id_usuario', idUsuario.ToString);
         FServiceCategoria.ListarRegistro;

      end, TerminateCategorias);

   finally

   end;
   {$endregion'}

end;

procedure TeasyPoupeiCategoriaPesq.lvCategoriaItemClick(const Sender: TObject;
  const AItem: TListViewItem);
begin
   if NOT Assigned(easyPoupeiCategoria) then
      Application.CreateForm(TeasyPoupeiCategoria, easyPoupeiCategoria);

   easyPoupeiCategoria.ExecuteOnClose := ListarCategorias;
   easyPoupeiCategoria.id_categoria   := Aitem.Tag;
   easyPoupeiCategoria.idUsuario      := idUsuario;
   easyPoupeiCategoria.Show;

end;

procedure TeasyPoupeiCategoriaPesq.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := TCloseAction.caFree;
  FServiceCategoria.DisposeOf;
  easyPoupeiCategoriaPesq := nil;
end;

procedure TeasyPoupeiCategoriaPesq.FormShow(Sender: TObject);
begin
   FServiceCategoria := TeasyServicesCategoria.Create(Self);
   ListarCategorias;

end;


procedure TeasyPoupeiCategoriaPesq.imgAddClick(Sender: TObject);
begin
  if NOT Assigned(easyPoupeiCategoria) then
    Application.CreateForm(TeasyPoupeiCategoria, easyPoupeiCategoria);

  easyPoupeiCategoria.ExecuteOnClose := ListarCategorias;
  easyPoupeiCategoria.id_categoria   := 0;
  easyPoupeiCategoria.idUsuario      := idUsuario;

  easyPoupeiCategoria.Show;
end;

procedure TeasyPoupeiCategoriaPesq.imgFecharClick(Sender: TObject);
begin
   Close;
end;

end.
