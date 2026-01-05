unit easy.poupei.lancamento.pesq;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Objects,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts, FMX.ListView.Types,
  FMX.ListView.Appearances, FMX.ListView.Adapters.Base, FMX.ListView,
  easy.services.lancamento, System.StrUtils, System.DateUtils, FMXTee.Engine,
  FMXTee.Procs, FMXTee.Chart, FMXTee.Series, FMX.TabControl, System.Classes,
  System.Generics.Collections, System.Generics.Defaults, System.Math;

type
  TDespesa = record
    Nome: string;
    Valor: Single;
    Cor: TAlphaColor;
  end;


type
  TeasyPoupeiLancamentoPesq = class(TForm)

    lytLancamentoTop: TLayout;
    Label7: TLabel;
    imgFechar: TImage;
    imgAdd: TImage;
    recMeses: TRectangle;
    rectMeses: TRectangle;
    lblData: TLabel;
    imgPrior: TImage;
    imgNext: TImage;
    rectAbas: TRectangle;
    lytResultado: TLayout;
    Label1: TLabel;
    lblTotRec: TLabel;
    Label3: TLabel;
    lblTotDesp: TLabel;
    Label5: TLabel;
    lblSaldo: TLabel;
    lvLancamentos: TListView;
    Label2: TLabel;
    rdbSemanal: TRadioButton;
    rdbQuinzenal: TRadioButton;
    rdbTodos: TRadioButton;
    rdb15: TRadioButton;
    rdb30: TRadioButton;
    recQuinzenal: TRectangle;
    rdbCategoria: TRadioButton;
    pnlCategoriaLancamento: TPanel;
    lvCategoriaLancamento: TListView;
    ChartLancamento: TChart;
    TabPadrao: TTabControl;
    TabItemPrincipal: TTabItem;
    TabItemResultado: TTabItem;
    TabItemGrafico: TTabItem;
    lblTodos: TLabel;
    recGrafico: TRectangle;
    lytGrafito: TLayout;
    lytVoltar: TLayout;
    imgVoltarGrafico: TImage;
    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure imgAddClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure lvLancamentosItemClick(const Sender: TObject;
      const AItem: TListViewItem);
    procedure imgNextClick(Sender: TObject);
    procedure imgPriorClick(Sender: TObject);
    procedure rdbSemanalClick(Sender: TObject);
    procedure rdbQuinzenalClick(Sender: TObject);
    procedure rdbTodosClick(Sender: TObject);
    procedure rdb15Click(Sender: TObject);
    procedure rdbCategoriaClick(Sender: TObject);
    procedure lblTodosClick(Sender: TObject);
    procedure imgVoltarGraficoClick(Sender: TObject);
  private

    FidUsuario: integer;
    FData: TDateTime;
    FServiceLancamento: TeasyServicesLancamento;
    FServiceLancamentoAux: TeasyServicesLancamento;

    ListaDespesas: TList<TDespesa>;
    ValoresFinais: TArray<Single>;
    EtapaAtual: Integer;
    ReceitaMensal: Single;

    procedure prc_AtualizarGrafico;

    { Private declarations }
  public
    { Public declarations }
    property idUsuario: integer read FidUsuario write FidUsuario;
    procedure prc_ListarLancamentos;
    procedure prc_TerminateLancamentos(Sender: TObject);
    procedure AddLancamentoLv(id_lancamento: integer;
                              descricao, categoria,
                              dt, tipo: string;
                              valor: double);

    procedure AddCategoriaLancamento(id_categoria: integer;
                                     tipo, categoria: string;
                                     valor: double);
    procedure prc_ListarCategoriaLancamento;
    procedure prc_TerminateCategoriaLancamentos(Sender: TOBject);

    procedure prc_NavegacaoMes(param: integer);
    procedure prc_ListarLancamentosData;

  end;

var
  easyPoupeiLancamentoPesq: TeasyPoupeiLancamentoPesq;

implementation

uses
   easy.poupei.lancamento,
   uLoading,
   uFunctions_aux;

{$R *.fmx}

procedure TeasyPoupeiLancamentoPesq.AddCategoriaLancamento(
  id_categoria: integer; tipo, categoria: string; valor: double);

var
  Litem: TListViewItem;

begin
   // Adiciona item à ListView
   Litem := lvCategoriaLancamento.Items.Add;
   Litem.Height := 50;
   Litem.Tag := id_categoria;

   TListItemText(Litem.Objects.FindDrawable('txtTipo')).Text      := tipo;
   TListItemText(Litem.Objects.FindDrawable('txtCategoria')).Text := categoria;
   TListItemText(Litem.Objects.FindDrawable('txtValor')).Text     := FormatFloat('R$#,##0.00', valor);

end;


procedure TeasyPoupeiLancamentoPesq.AddLancamentoLv(id_lancamento: integer;
  descricao, categoria, dt, tipo: string; valor: double);

var
   Litem: TListViewItem;

begin
   Litem        := lvLancamentos.Items.Add;
   Litem.Height := 50;
   Litem.Tag    := id_lancamento;

   TListItemText(Litem.Objects.FindDrawable('txtDescricao')).Text := descricao;
   TListItemText(Litem.Objects.FindDrawable('txtCategoria')).Text := categoria;
   TListItemText(Litem.Objects.FindDrawable('txtData')).Text      := Copy(dt, 1, 5);

   TListItemText(Litem.Objects.FindDrawable('txtValor')).Text :=
                 ifthen(tipo = '0', '-', '') +
                 FormatFloat('R$#,##0.00', valor);

end;

procedure TeasyPoupeiLancamentoPesq.prc_AtualizarGrafico;

const
   LCores: array[0..6] of TAlphaColor = (
      $FF2196F3, $FFFFC107, $FF4CAF50, $FFF44336,
      $FF9C27B0, $FF00BCD4, $FF795548
  );
var
   LSerie: TBarSeries;
   LContador: Integer;
   LDespesa: TDespesa;
begin
   {$region 'prc_AtualizarGrafico'}
   ChartLancamento.BeginUpdate;
   ChartLancamento.SeriesList.Clear;
   ChartLancamento.Legend.Visible     := False;
   ChartLancamento.Title.Font.Size    := 10;
   ChartLancamento.Title.Text.Text    := 'Receitas X Despesas';
   ChartLancamento.Title.Font.Style   := [TFontStyle.fsBold];
   ChartLancamento.Title.Font.Color   := TAlphaColors.Darkblue;
   ChartLancamento.MarginBottom       := 5;
   ChartLancamento.BottomAxis.Visible := False;

   LSerie               := TBarSeries.Create(Self);
   LSerie.ParentChart   := ChartLancamento;
   LSerie.Marks.Visible := True;
   LSerie.Marks.Style   := smsLabel;

   ChartLancamento.AddSeries(LSerie);

   // Estilo dos rótulos (marks)
   LSerie.Marks.Visible    := True;
   LSerie.Marks.Style      := smsLabel;
   LSerie.Marks.Font.Size  := 8;
   LSerie.Marks.Font.Style := [TFontStyle.fsBold];
   LSerie.Marks.Font.Color := TAlphaColors.Black;

   for LContador := 0 to ListaDespesas.Count - 1 do
   begin
      LDespesa                 := ListaDespesas[LContador];
      LDespesa.Cor             := LCores[LContador mod Length(LCores)];
      ListaDespesas[LContador] := LDespesa;

      LSerie.AddBar(
          LDespesa.Valor,
          Format('%s (%.1f%%)', [
          LDespesa.Nome, (LDespesa.Valor / ReceitaMensal) * 100 ]),
      LDespesa.Cor
    );

   end;
   ChartLancamento.EndUpdate;
   {$endregion}

end;

procedure TeasyPoupeiLancamentoPesq.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
   Action := TCloseAction.caFree;
   easyPoupeiLancamentoPesq := nil;

end;

procedure TeasyPoupeiLancamentoPesq.FormShow(Sender: TObject);
begin
   FData := now;
   prc_ListarLancamentos;

end;

procedure TeasyPoupeiLancamentoPesq.imgAddClick(Sender: TObject);
begin
   if NOT Assigned(easyPoupeiLancamento) then
      Application.CreateForm(TeasyPoupeiLancamento, easyPoupeiLancamento);

   easyPoupeiLancamento.ExecuteOnClose := prc_ListarLancamentos;
   easyPoupeiLancamento.id_lancamento  := 0;
   easyPoupeiLancamento.idUsuario      := idUsuario;
   easyPoupeiLancamento.Show;

end;

procedure TeasyPoupeiLancamentoPesq.imgFecharClick(Sender: TObject);
begin
   Close;
end;

procedure TeasyPoupeiLancamentoPesq.imgNextClick(Sender: TObject);
begin
  prc_NavegacaoMes(1);

end;

procedure TeasyPoupeiLancamentoPesq.imgPriorClick(Sender: TObject);
begin
   prc_NavegacaoMes(-1);

end;

procedure TeasyPoupeiLancamentoPesq.imgVoltarGraficoClick(Sender: TObject);
begin
   tabPadrao.TabIndex := 0;
end;

procedure TeasyPoupeiLancamentoPesq.lblTodosClick(Sender: TObject);
begin
   TabPadrao.TabIndex := 2;

end;

procedure TeasyPoupeiLancamentoPesq.lvLancamentosItemClick(
  const Sender: TObject; const AItem: TListViewItem);
begin
   if NOT Assigned(easyPoupeiLancamento) then
      Application.CreateForm(TeasyPoupeiLancamento, easyPoupeiLancamento);

   easyPoupeiLancamento.ExecuteOnClose := prc_ListarLancamentos;
   easyPoupeiLancamento.id_lancamento  := AItem.Tag;
   easyPoupeiLancamento.idUsuario      := idUsuario;

   easyPoupeiLancamento.Show;

end;

procedure TeasyPoupeiLancamentoPesq.prc_ListarCategoriaLancamento;
begin
   {$region 'prc_ListarCategoriaLancamento'}
   lvCategoriaLancamento.Items.Clear;
   TLoading.Show(easyPoupeiLancamentoPesq);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamentoAux := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamentoAux.Request
           .AddParam('id_usuario', idUsuario.ToString);

         FServiceLancamentoAux.Request
           .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

         FServiceLancamentoAux.Request
           .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

          FServiceLancamentoAux.prc_ListarLancamentosCategoria;
      finally

      end;

   end, prc_TerminateCategoriaLancamentos);
   {$endregion'}

end;

procedure TeasyPoupeiLancamentoPesq.prc_ListarLancamentos;
begin
   {$region 'prc_ListarLancamentos'}
   lvLancamentos.Items.Clear;
   lblData.Text := MonthDescription(FData) + ' / ' + FormatDateTime('yyyy', FData);
   TLoading.Show(easyPoupeiLancamentoPesq);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamento := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamento.Request
           .AddParam('id_usuario', idUsuario.ToString);

         FServiceLancamento.Request
           .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

         FServiceLancamento.Request
           .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

          FServiceLancamento.ListarRegistro;
      finally

      end;

   end, prc_TerminateLancamentos);
   {$endregion'}

end;

procedure TeasyPoupeiLancamentoPesq.prc_ListarLancamentosData;

begin
   {$region 'prc_ListarLancamentosData'}
   lvLancamentos.Items.Clear;
   lblData.Text := MonthDescription(FData) + ' / ' + FormatDateTime('yyyy', FData);

   TLoading.Show(easyPoupeiLancamentoPesq);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamento := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamento.Request
           .AddParam('id_usuario', idUsuario.ToString);

         if (Not(rdbTodos.IsChecked)) then
         begin
            FServiceLancamento.Request
              .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

            FServiceLancamento.Request
              .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

            if (rdbSemanal.IsChecked) then
            begin

               FServiceLancamento.Request
                 .AddParam('7', idUsuario.ToString);
            end

            else
            if (Not(rdbQuinzenal.IsChecked) ) then
            begin
               if (rdb15.IsChecked) then
               begin
                  FServiceLancamento.Request
                     .AddParam('15', idUsuario.ToString);
               end

               else
               if (rdb30.IsChecked) then
               begin
                  FServiceLancamento.Request
                     .AddParam('30', idUsuario.ToString);
               end;

            end

            else
            if (rdbTodos.IsChecked) then
            begin
               FServiceLancamento.Request
                 .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

               FServiceLancamento.Request
                 .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

            end;

         end

         else
         begin
            FServiceLancamento.Request
              .AddParam('dataIni', FormatDateTime('yyyy-mm-dd', StartOfTheMonth(FData)));

            FServiceLancamento.Request
              .AddParam('dataFim', FormatDateTime('yyyy-mm-dd', EndOfTheMonth(FData)));

         end;

         FServiceLancamento.ListarRegistro;

      finally

      end;

   end, prc_TerminateLancamentos);
   {$endregion'}

end;

procedure TeasyPoupeiLancamentoPesq.prc_NavegacaoMes(param: integer);
begin
  FData.AddMonth(param);
  prc_ListarLancamentosData;

end;

procedure TeasyPoupeiLancamentoPesq.prc_TerminateCategoriaLancamentos(Sender: TOBject);
var
   LDespesa: TDespesa;
   LOutros: TDespesa;

begin
   {$region 'prc_TerminateCategoriaLancamentos'}
   TLoading.Hide;

   // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;

   end;

   ListaDespesas := TList<TDespesa>.Create;
   listadespesas.Clear;

   // Inicializa "Outros"
   LOutros.Valor := 0;
   LOutros.Cor := $FFCCCCCC; // cinza claro

   While (Not (FServiceLancamentoAux.mtAux.Eof) ) do
   begin
      AddCategoriaLancamento(FServiceLancamentoAux.mtAux.FieldByName('id_categoria').AsInteger,
                             FServiceLancamentoAux.mtAux.FieldByName('tipo').AsString,
                             FServiceLancamentoAux.mtAux.FieldByName('categoria').AsString,
                             FServiceLancamentoAux.mtAux.FieldByName('valor_lancamento').AsFloat);

      LDespesa.Nome  := FServiceLancamentoAux.mtAux.FieldByName('categoria').AsString;
      LDespesa.Valor := FServiceLancamentoAux.mtAux.FieldByName('valor_lancamento').AsFloat;

      if (FServiceLancamentoAux.mtAux.FieldByName('tipo').AsString = 'RECEITA') then
      begin
         ReceitaMensal := LDespesa.Valor;
         FServiceLancamentoAux.mtAux.Next;
         Continue;
      end;

      // Agrupa despesas pequenas
      if (LDespesa.Valor / ReceitaMensal) < 0.02 then
         LOutros.Valor := LOutros.Valor + LDespesa.Valor
      else
         ListaDespesas.Add(LDespesa);

      FServiceLancamentoAux.mtAux.Next;

      if LOutros.Valor > 0 then
         ListaDespesas.Add(LOutros);

   end;

   if (ReceitaMensal > 0) then
      prc_AtualizarGrafico;

   {$endregion'}

end;

procedure TeasyPoupeiLancamentoPesq.prc_TerminateLancamentos(Sender: TObject);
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

procedure TeasyPoupeiLancamentoPesq.rdb15Click(Sender: TObject);
begin
   recQuinzenal.Visible := False;
   prc_ListarLancamentosData;

end;

procedure TeasyPoupeiLancamentoPesq.rdbCategoriaClick(Sender: TObject);
begin
   tabPadrao.TabIndex := 1;
   pnlCategoriaLancamento.Visible := (Not(rdbCategoria.IsChecked));
   prc_ListarCategoriaLancamento;

end;

procedure TeasyPoupeiLancamentoPesq.rdbQuinzenalClick(Sender: TObject);
begin
  recQuinzenal.Visible           := Not(rdbQuinzenal.IsChecked);
  pnlCategoriaLancamento.Visible := rdbQuinzenal.IsChecked;

end;

procedure TeasyPoupeiLancamentoPesq.rdbSemanalClick(Sender: TObject);
begin
   recQuinzenal.Visible           := rdbSemanal.IsChecked;
   pnlCategoriaLancamento.Visible := rdbSemanal.IsChecked;
   prc_ListarLancamentosData;

end;

procedure TeasyPoupeiLancamentoPesq.rdbTodosClick(Sender: TObject);
begin
   recQuinzenal.Visible           := rdbTodos.IsChecked;
   pnlCategoriaLancamento.Visible := rdbTodos.IsChecked;
   prc_ListarLancamentosData;

end;

end.
