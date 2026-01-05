unit easy.poupei.lancamento;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Objects,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Layouts, FMX.DateTimeCtrls,
  FMX.Edit, uCombobox, easy.services.categoria, easy.services.lancamento,
  FMX.DialogService, uFancyDialog, FMX.Ani;

type

  TExecuteOnClose = procedure of object;

  TeasyPoupeiLancamento = class(TForm)
    lytNovoLancamento: TLayout;
    lblTitulo: TLabel;
    imgFechar: TImage;
    imgSalvar: TImage;
    lytControle: TLayout;
    edtDescricao: TEdit;
    lytValorTipo: TLayout;
    edtValor: TEdit;
    recTipo: TRectangle;
    lblReceita: TLabel;
    lblDespesa: TLabel;
    dtLanc: TDateEdit;
    lytDel: TLayout;
    imgDelete: TImage;
    rectCategoria: TRectangle;
    lblCategoria: TLabel;
    Image1: TImage;
    edtID: TEdit;
    procedure imgFecharClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure rectCategoriaClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure imgSalvarClick(Sender: TObject);
    procedure lblDespesaClick(Sender: TObject);
    procedure lblReceitaClick(Sender: TObject);
    procedure imgDeleteClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure edtValorTyping(Sender: TObject);
  private
    FExecuteOnClose: TExecuteOnClose;
    FidUsuario: integer;
    Fid_lancamento: integer;
    comboCategoria: TCustomCombobox;

    FServiceCategoria: TeasyServicesCategoria;
    FServiceLancamento: TeasyServicesLancamento;
    Ftipo: string;
    fancy : TFancyDialog;

    procedure prc_MontaCustomCombo;
    procedure prc_CarregarTela;
    procedure prc_TerminateTela(Sender: TObject);
    procedure prc_GravarAlterar;
    procedure prc_TerminateGravar(Sender: TObject);
    procedure SetTipo(tp: string);
    procedure prc_DadosLancamentos(id_lanc: integer);
    procedure prc_TerminateDados(Sender: TObject);
    procedure prc_ExcluirLancamento(Sender: TObject);

    {$IFDEF MSWINDOWS}
    procedure onClickCategoria(Sender: TObject);
    {$ELSE}
    procedure onClickCategoria(Sender: TObject; const Point: TPointF);
    {$ENDIF}


    { Private declarations }
  public
    { Public declarations }
    property ExecuteOnClose: TExecuteOnClose read FExecuteOnClose write FExecuteOnClose;
    property id_lancamento: integer read Fid_lancamento write Fid_lancamento;
    property idUsuario: integer read FidUsuario write FidUsuario;

  end;

var
  easyPoupeiLancamento: TeasyPoupeiLancamento;

implementation

uses
  uLoading, uFunctions, uFunctions_aux;

{$R *.fmx}

procedure TeasyPoupeiLancamento.edtValorTyping(Sender: TObject);
begin

   TThread.Queue(nil,
   procedure
   var
      txt, txt2, texto: string;
      x: integer;
   begin
      txt   := edtValor.Text;
      txt2  := EmptyStr;
      for x := 0 to Length(txt) - 1 do
         if (txt.Chars[x] In ['0' .. '9']) then
           txt2 := txt2 + txt.Chars[x];

      txt   := txt2;
      texto := FormatFloat('#,##0.00', StrToFloatDef(txt, 0) / 100);
      edtValor.Text := Texto;

      edtValor.GoToTextEnd;

   end);
end;

procedure TeasyPoupeiLancamento.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := TCloseAction.caFree;
  fancy.DisposeOf;
  easyPoupeiLancamento := nil;

end;

procedure TeasyPoupeiLancamento.FormCreate(Sender: TObject);
begin
   fancy := TFancyDialog.Create(easyPoupeiLancamento);

end;

procedure TeasyPoupeiLancamento.FormShow(Sender: TObject);
begin
   FServiceCategoria  := TeasyServicesCategoria.Create(Self);
   prc_CarregarTela;
end;

procedure TeasyPoupeiLancamento.imgDeleteClick(Sender: TObject);
begin
   {$region 'imgDeleteClick'}
   fancy.Show(TIconDialog.Question, 'Confirmação', 'Confrirma exclusão do registro?',
               'Sim', prc_ExcluirLancamento, 'Não');
   {$endregion'}

end;

procedure TeasyPoupeiLancamento.imgFecharClick(Sender: TObject);
begin
   Close;

end;

procedure TeasyPoupeiLancamento.imgSalvarClick(Sender: TObject);
begin
   {$region  'dados'}
   if (Not(TFunctions.VerficarGravacaoAux(edtDescricao.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Descrição é de preenchimento obrigatório. Verifique', 'OK');
      edtDescricao.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacao(edtValor.Text)) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Valor é de preenchimento obrigatório. Verifique', 'OK');
      edtValor.SetFocus;
      Exit;
   end;

   if (Not(TFunctions.VerficarGravacao(comboCategoria.DescrItem)  or
      (Not(TFunctions.VerficarGravacao(Ftipo)) ) ) ) then
   begin
      fancy.Show(TIconDialog.Warning, 'Aviso', 'O campo Escolha uma categoria é de preenchimento obrigatório. Verifique', 'OK');
      Exit;
   end;

   TLoading.Show(easyPoupeiLancamento);

   TLoading.ExecuteThread(procedure
   begin
      prc_GravarAlterar;

   end, prc_TerminateGravar);
  {$endregion}

end;

procedure TeasyPoupeiLancamento.lblDespesaClick(Sender: TObject);
begin
   SetTipo('0');
end;

procedure TeasyPoupeiLancamento.lblReceitaClick(Sender: TObject);
begin
   SetTipo('1');

end;

{$IFDEF MSWINDOWS}
procedure TeasyPoupeiLancamento.onClickCategoria(Sender: TObject);
{$ELSE}
procedure TeasyPoupeiLancamento.onClickCategoria(Sender: TObject; const Point: TPointF);
{$ENDIF}
begin
    comboCategoria.HideMenu;
    lblCategoria.Text := comboCategoria.DescrItem;  // Mercado
    lblCategoria.Tag  := comboCategoria.CodItem.ToInteger; // 1
end;


procedure TeasyPoupeiLancamento.prc_CarregarTela;
begin
   {$region 'prc_CarregarTela'}
   if id_lancamento > 0 then
   begin
      imgDelete.Visible := true;
      lblTitulo.Text    := 'Editar Lançamento';
   end;

   TLoading.Show(easyPoupeiLancamento);

   TLoading.ExecuteThread(procedure
   begin
      FServiceCategoria.Request
        .AddParam('id_usuario', idUsuario.ToString);

      FServiceCategoria.ListarRegistro;

   end, prc_TerminateTela);
   {$endregion'}

end;

procedure TeasyPoupeiLancamento.prc_DadosLancamentos(id_lanc: integer);
begin
   {$region 'prc_DadosLancamentos'}
   FServiceLancamento := TeasyServicesLancamento.Create(Self);

   TLoading.Show(easyPoupeiLancamento);

   TLoading.ExecuteThread(procedure
   begin
         FServiceLancamento.Request
         .AddParam('id_usuario', idUsuario.ToString);

      FServiceLancamento.Request
         .AddParam('id', id_lanc.ToString);

      FServiceLancamento.ListarRegistro;
   end, prc_TerminateDados);
   {$endregion}

end;

procedure TeasyPoupeiLancamento.prc_ExcluirLancamento(Sender: TObject);
begin
   {$region  'prc_ExcluirLancamento'}
   TLoading.Show(easyPoupeiLancamento);

   TLoading.ExecuteThread(procedure
   begin
      FServiceLancamento := TeasyServicesLancamento.Create(Self);
      try
         FServiceLancamento.prc_Excluir(id_lancamento.ToString);
      finally
         FreeAndNil (FServiceLancamento);
      end;

   end, prc_TerminateGravar);
   {$endregion}

end;

procedure TeasyPoupeiLancamento.prc_GravarAlterar;

var
   LValorLancamento: String;
begin

   {$region  'prc_GravarAlterar'}
   FServiceLancamento := TeasyServicesLancamento.Create(Self);
   try
      FServiceLancamento.mtCadastro.Open;
      FServiceLancamento.mtCadastro.Edit;

      FServiceLancamento.mtCadastro.FieldByName('id_categoria').AsInteger     := lblCategoria.Tag;
      FServiceLancamento.mtCadastro.FieldByName('id_usuario').AsInteger       := idUsuario;
      FServiceLancamento.mtCadastro.FieldByName('descricao').AsString         := Trim(edtDescricao.Text);
      LValorLancamento := StringReplace(edtValor.Text, '.','',[rfReplaceAll]);
      FServiceLancamento.mtCadastro.FieldByName('valor').AsString             := LValorLancamento;
      FServiceLancamento.mtCadastro.FieldByName('tipo').AsInteger             := Ftipo.toInteger;
      FServiceLancamento.mtCadastro.FieldByName('data_lancamento').AsDateTime := dtLanc.date;

      if (edtID.Text = EmptyStr) or
         (edtID.Text = '0') then
      begin
         FServiceLancamento.prc_Gravar(0);
         edtID.Text := FServiceLancamento.mtCadastroid.AsString;
      end

      else
      begin
         FServiceLancamento.mtCadastroid.AsString := edtID.Text;
         FServiceLancamento.prc_Gravar(1); //verbo PUT
      end;

   finally
      FreeAndNil (FServiceLancamento);

   end;
   {$endregion'}

end;

procedure TeasyPoupeiLancamento.prc_MontaCustomCombo;
begin
   {$region 'prc_MontaCustomCombo'}
   comboCategoria                     := TCustomCombobox.Create(easyPoupeiLancamento);
   comboCategoria.TitleMenuText       := 'Categorias';
   comboCategoria.TitleFontSize       := 16;
   comboCategoria.TitleFontColor      := $FF4162FF;
   comboCategoria.SubTitleMenuText    := 'Escolha um endereço abaixo:';
   comboCategoria.SubTitleFontSize    := 10;
   comboCategoria.SubTitleFontColor   := $FFA3A3A3;
   comboCategoria.BackgroundColor     := $FFFFFFFF;
   comboCategoria.ItemBackgroundColor := $FFF2F2F8;
   comboCategoria.ItemFontSize        := 15;
   comboCategoria.ItemFontColor       := $FF020202;

   comboCategoria.OnClick := onClickCategoria;

   comboCategoria.ClearAll;
   while (NOT (FServiceCategoria.mtPesquisa.Eof)) do
   begin
      comboCategoria.AddItem(FServiceCategoria.mtPesquisa.FieldByName('id').AsString,
                             FServiceCategoria.mtPesquisa.FieldByName('descricao').AsString);

      FServiceCategoria.mtPesquisa.Next;
   end;
   {$endregion}

end;

procedure TeasyPoupeiLancamento.prc_TerminateDados(Sender: TObject);
begin
   {$region 'prc_TerminateDados'}
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;

   edtDescricao.Text := FServiceLancamento.mtPesquisa.FieldByName('descricao').AsString;
   edtValor.Text     := FormatFloat('#,##0.00', FServiceLancamento.mtPesquisa.FieldByName('valor').AsFloat);
   lblCategoria.Text := FServiceLancamento.mtPesquisa.FieldByName('categoria').AsString;
   lblCategoria.Tag  := FServiceLancamento.mtPesquisa.FieldByName('id_categoria').AsInteger;
   dtLanc.Date       := FServiceLancamento.mtPesquisa.FieldByName('data_lancamento').AsDateTime;
   SetTipo(FServiceLancamento.mtPesquisa.FieldByName('tipo').AsString);
   FTipo             := FServiceLancamento.mtPesquisa.FieldByName('tipo').AsString;
   edtID.Text        := FServiceLancamento.mtPesquisa.FieldByName('id').AsString;
   {$endregion'}

end;

procedure TeasyPoupeiLancamento.prc_TerminateGravar(Sender: TObject);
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

  close;

end;

procedure TeasyPoupeiLancamento.prc_TerminateTela(Sender: TObject);
begin
   TLoading.Hide;

  // Se deu erro na thread
   if Assigned(TThread(Sender).FatalException) then
   begin
      showmessage(Exception(TThread(sender).FatalException).Message);
      exit;
   end;
   prc_MontaCustomCombo;

   if id_lancamento > 0 then
      prc_DadosLancamentos(id_lancamento)

   else
   begin
      SetTipo('0');
      dtLanc.Date := Date;
   end;

end;

procedure TeasyPoupeiLancamento.rectCategoriaClick(Sender: TObject);
begin
   comboCategoria.ShowMenu;

end;


procedure TeasyPoupeiLancamento.SetTipo(tp: string);
begin
   Ftipo := tp;
   if Ftipo = '0' then
   begin
      lblReceita.FontColor := $FF959595;
      lblDespesa.FontColor := $FF4EB939;
   end
   else
   begin
      lblDespesa.FontColor := $FF959595;
      lblReceita.FontColor := $FF4EB939;
   end;

end;

end.
