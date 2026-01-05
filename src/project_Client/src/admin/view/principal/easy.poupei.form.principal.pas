unit easy.poupei.form.principal;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Objects, FMX.Layouts,
  FMX.ListView.Types, FMX.ListView.Appearances, FMX.ListView.Adapters.Base,
  FMX.ListView, easy.services.lancamento, system.StrUtils, FMX.Ani,
  easy.services.login;

type
  TeasyPoupeiFormPrincipal = class(TForm)
    recVisualizacao: TRectangle;
    lytToolbar1: TLayout;
    Image1: TImage;
    lytVisualizacao: TLayout;
    lytSaldo: TLayout;
    imgVisualizacao: TImage;
    Label1: TLabel;
    lblSaldo: TLabel;
    Layout4: TLayout;
    lytTotalReceitas: TLayout;
    imgPrior: TImage;
    Label3: TLabel;
    lblTotRec: TLabel;
    lytTotalDesepsas: TLayout;
    imgNext: TImage;
    Label5: TLabel;
    lblTotDesp: TLabel;
    recUltimosLancamentos: TRectangle;
    Label7: TLabel;
    lblTodos: TLabel;
    rectBottomAbas: TRectangle;
    lytMenu: TLayout;
    rectAbas: TRectangle;
    imgAbaHome: TImage;
    imgAbaLanc: TImage;
    imgAbaConfig: TImage;
    imgAdd: TImage;
    lvLancamentos: TListView;
    lytVoltar: TLayout;
    imgVoltar: TImage;
    Label4: TLabel;
    FloatAnimationVoltar: TFloatAnimation;
    procedure imgAbaConfigClick(Sender: TObject);
    procedure imgAbaLancClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure imgAddClick(Sender: TObject);
    procedure lblTodosClick(Sender: TObject);
    procedure imgAbaHomeClick(Sender: TObject);
    procedure lvLancamentosItemClick(const Sender: TObject;
      const AItem: TListViewItem);
  private
    FidUsuario: integer;
    FServiceLancamento: TeasyServicesLancamento;
    FServiceUsuario: TeasyServicesLogin;

    { Private declarations }
  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
    procedure prc_ListarUltLancamentos;
    procedure prc_TerminateLancamentos(Sender: TObject);
    procedure AddLancamentoLv(id_lancamento: integer;
                              descricao, categoria,
                              dt, tipo: string;
                              valor: double);
  end;

var
  easyPoupeiFormPrincipal: TeasyPoupeiFormPrincipal;

implementation

uses
  uLoading,
  DAO.Connection,
  uFunctions,
  System.IOUtils,
  easy.poupei.config,
  easy.poupei.lancamento,
  System.DateUtils, easy.poupei.lancamento.pesq;

{$R *.fmx}

procedure TeasyPoupeiFormPrincipal.AddLancamentoLv(id_lancamento: integer;
  descricao, categoria, dt, tipo: string; valor: double);

var
   Litem: TListViewItem;

begin
   {$region 'AddLancamentoLv'}
   Litem := lvLancamentos.Items.Add;
   Litem.Height := 50;
   Litem.Tag := id_lancamento;

   TListItemText(Litem.Objects.FindDrawable('txtDescricao')).Text := descricao;
   TListItemText(Litem.Objects.FindDrawable('txtCategoria')).Text := categoria;
   TListItemText(Litem.Objects.FindDrawable('txtData')).Text := Copy(dt, 1, 5);


   TListItemText(Litem.Objects.FindDrawable('txtValor')).Text :=
                 ifthen(tipo = '0', '-', '') +
                 FormatFloat('R$#,##0.00', valor);
   {$endregion'}

end;

procedure TeasyPoupeiFormPrincipal.FormShow(Sender: TObject);
begin
   prc_ListarUltLancamentos;

end;

procedure TeasyPoupeiFormPrincipal.imgAbaConfigClick(Sender: TObject);
begin
   if NOT Assigned(EasyPoupeiFormConfig) then
      Application.CreateForm(TEasyPoupeiFormConfig, EasyPoupeiFormConfig);

   EasyPoupeiFormConfig.idUsuario := idUsuario;

   EasyPoupeiFormConfig.Show;

end;

procedure TeasyPoupeiFormPrincipal.imgAbaHomeClick(Sender: TObject);
begin
   prc_ListarUltLancamentos;
end;

procedure TeasyPoupeiFormPrincipal.imgAbaLancClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiLancamentoPesq) then
      Application.CreateForm(TeasyPoupeiLancamentoPesq, easyPoupeiLancamentoPesq);

   easyPoupeiLancamentoPesq.idUsuario := idUsuario;
   easyPoupeiLancamentoPesq.Show;

end;

procedure TeasyPoupeiFormPrincipal.imgAddClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiLancamento) then
      Application.CreateForm(TeasyPoupeiLancamento, easyPoupeiLancamento);

   easyPoupeiLancamento.idUsuario := idUsuario;
   easyPoupeiLancamento.Show;

end;

procedure TeasyPoupeiFormPrincipal.lblTodosClick(Sender: TObject);
begin
  if NOT Assigned(easyPoupeiLancamentoPesq) then
    Application.CreateForm(TeasyPoupeiLancamentoPesq, easyPoupeiLancamentoPesq);

  easyPoupeiLancamentoPesq.idUsuario := idUsuario;
  easyPoupeiLancamentoPesq.Show;

end;

procedure TeasyPoupeiFormPrincipal.lvLancamentosItemClick(const Sender: TObject;
  const AItem: TListViewItem);
begin
   if NOT Assigned(easyPoupeiLancamento) then
      Application.CreateForm(TeasyPoupeiLancamento, easyPoupeiLancamento);

   easyPoupeiLancamento.ExecuteOnClose := prc_ListarUltLancamentos;
   easyPoupeiLancamento.id_lancamento  := AItem.Tag;
   easyPoupeiLancamento.idUsuario      := idUsuario;

   easyPoupeiLancamento.Show;

end;

procedure TeasyPoupeiFormPrincipal.prc_ListarUltLancamentos;
begin
   {$region 'prc_ListarUltLancamentos'}
   TLoading.Show(easyPoupeiFormPrincipal);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamento := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamento.Request
           .AddParam('id_usuario', idUsuario.ToString);

         FServiceLancamento.Request
           .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(date)));

         FServiceLancamento.Request
           .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(date)));

          FServiceLancamento.ListarRegistro;
      finally

      end;

   end, prc_TerminateLancamentos);
   {$endregion'}

end;

procedure TeasyPoupeiFormPrincipal.prc_TerminateLancamentos(Sender: TObject);

var
   Ltot_rec,
   Ltot_desp: Double;
begin
   {$region 'prc_TerminateLancamentos'}
   TLoading.Hide;

   // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   Ltot_rec  := 0;
   Ltot_desp := 0;
   lvLancamentos.Items.Clear;
   while (NOT (FServiceLancamento.mtPesquisa.Eof) ) do
   begin
      AddLancamentoLv(FServiceLancamento.mtPesquisa.FieldByName('id').AsInteger,
                      FServiceLancamento.mtPesquisa.FieldByName('descricao').AsString,
                      FServiceLancamento.mtPesquisa.FieldByName('categoria').AsString,
                      FServiceLancamento.mtPesquisa.FieldByName('data_lancamento').AsString,
                      FServiceLancamento.mtPesquisa.FieldByName('tipo').AsString,
                      FServiceLancamento.mtPesquisa.FieldByName('valor').AsFloat);

      if FServiceLancamento.mtPesquisa.FieldByName('tipo').AsString = '0' then
         Ltot_desp := Ltot_desp + FServiceLancamento.mtPesquisa.FieldByName('valor').AsFloat
      else
         Ltot_rec := Ltot_rec + FServiceLancamento.mtPesquisa.FieldByName('valor').AsFloat;


      FServiceLancamento.mtPesquisa.Next;
   end;

   lblTotRec.Text  := FormatFloat('R$#,##0.00', Ltot_rec);
   lblTotDesp.Text := FormatFloat('R$#,##0.00', Ltot_desp);
   lblSaldo.Text   := FormatFloat('R$#,##0.00', Ltot_rec - Ltot_desp);
   {$endregion'}

end;

end.
