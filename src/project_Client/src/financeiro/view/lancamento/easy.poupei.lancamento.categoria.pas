unit easy.poupei.lancamento.categoria;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.ListView.Types, FMX.ListView.Appearances, FMX.ListView.Adapters.Base,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Objects, FMX.ListView,
  easy.services.lancamento, System.DateUtils;

type
  TeasyPoupeiLancamentoCategoria = class(TForm)
    lvLancamentosCategoria: TListView;
    recQuinzenal: TRectangle;
    rdb15: TRadioButton;
    rdb30: TRadioButton;
    procedure FormShow(Sender: TObject);
  private
    FidUsuario: integer;
    FServiceLancamentoCategoria: TeasyServicesLancamento;
    procedure AddLancamentoCategoria(tipo, categoria: string;
                                     valor: double);
    procedure prc_ListarLancamentosCategoria;


    { Private declarations }
  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;

  end;

var
  easyPoupeiLancamentoCategoria: TeasyPoupeiLancamentoCategoria;

implementation

uses
  uLoading;

{$R *.fmx}

{ TeasyPoupeiLancamentoCategoria }

procedure TeasyPoupeiLancamentoCategoria.AddLancamentoCategoria(tipo,
  categoria: string; valor: double);

var
   Litem: TListViewItem;

begin
   Litem := lvLancamentosCategoria.Items.Add;
   Litem.Height := 50;

   TListItemText(Litem.Objects.FindDrawable('txtTipo')).Text := tipo;

   TListItemText(Litem.Objects.FindDrawable('txtCategoria')).Text := categoria;
   TListItemText(Litem.Objects.FindDrawable('txtValor')).Text := FormatFloat('R$#,##0.00', valor);

end;

procedure TeasyPoupeiLancamentoCategoria.FormShow(Sender: TObject);
begin
   prc_ListarLancamentosCategoria;

end;

procedure TeasyPoupeiLancamentoCategoria.prc_ListarLancamentosCategoria;
begin
   {$region 'prc_ListarLancamentosCategoria'}
   lvLancamentosCategoria.Items.Clear;
   TLoading.Show(easyPoupeiLancamentoCategoria);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamentoCategoria := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamentoCategoria.Request
           .AddParam('id_usuario', idUsuario.ToString);

         FServiceLancamentoCategoria.Request
           .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

         FServiceLancamentoCategoria.Request
           .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

          FServiceLancamento.ListarRegistro;
      finally

      end;

   end, prc_TerminateLancamentos);
   {$endregion'}


end;

end.
