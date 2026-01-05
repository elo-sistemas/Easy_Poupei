unit easy.services.lancamento;

interface

uses
  System.SysUtils, System.Classes, Services.Base.Cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, DataSet.Serialize.Adapter.RESTRequest4D;

type
  TeasyServicesLancamento = class(TSevicesBaseCadastro)
    mtCadastroid: TLargeintField;
    mtCadastroid_usuario: TLargeintField;
    mtCadastroid_categoria: TLargeintField;
    mtCadastrodescricao: TWideStringField;
    mtCadastrovalor: TBCDField;
    mtCadastrotipo: TLargeintField;
    mtCadastrodata_lancamento: TDateField;
    mtPesquisaid: TLargeintField;
    mtPesquisaid_usuario: TLargeintField;
    mtPesquisaid_categoria: TLargeintField;
    mtPesquisadescricao: TWideStringField;
    mtPesquisavalor: TBCDField;
    mtPesquisatipo: TLargeintField;
    mtPesquisadata_lancamento: TDateField;
    mtPesquisacategoria: TWideStringField;
    mtAux: TFDMemTable;
    mtAuxid_categoria: TLargeintField;
    mtAuxtipo: TWideMemoField;
    mtAuxcategoria: TWideStringField;
    mtAuxvalor_lancamento: TFMTBCDField;
  private
    { Private declarations }
  public
    { Public declarations }
    procedure ListarRegistro; virtual;
    procedure prc_Gravar(AControle: Integer); virtual;
    procedure prc_ListarLancamentoId(const AId: String); virtual;
    procedure prc_Excluir(AId: string); virtual;
    procedure prc_ListarLancamentosCategoria;

  end;

var
  easyServicesLancamento: TeasyServicesLancamento;

implementation

uses
   RESTRequest4D,
   DataSet.Serialize,
   System.JSON,
   DAO.Connection,
   Providers.Session;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyServicesLancamento }

procedure TeasyServicesLancamento.ListarRegistro;
var
  LResponse: IResponse;

begin
   {$region 'ListarRegistro'}
   mtPesquisa.DisableControls;
   try
      LResponse := Request
        .ResourceSuffix(EmptyStr)
           {$IFDEF MSWINDOWS}
        .BaseURL(tconnection.fnc_BaseUrl)
           {$ELSE}
        .BaseURL('http://141.11.128.7:3001')
           {$ENDIF}
        .Resource('lancamentos/get')
        .Get;

      if (LResponse.StatusCode <> 200) then
         raise Exception.Create(LResponse.Content);

      if (mtPesquisa.Active) then
         mtPesquisa.EmptyDataSet;

      mtPesquisa.LoadFromJSON(LResponse.JSONValue.GetValue<TJSONArray>('data'), False);

      Request
        .ClearParams
        .AddParam('0', EmptyStr);

   finally
    mtPesquisa.EnableControls;

   end;
  {$endregion'}

end;

procedure TeasyServicesLancamento.prc_Excluir(AId: string);

var
   LResponse: IResponse;
begin
   {$region  'prc_Excluir'}
   Request
     .ClearBody
           {$IFDEF MSWINDOWS}
        .BaseURL(tconnection.fnc_BaseUrl)
           {$ELSE}
        .BaseURL('http://141.11.128.7:3001')
           {$ENDIF}
     .Resource('lancamentos')
               .AddBody(mtCadastro.ToJSONObject);
   LResponse := Request.ResourceSuffix(AId).Delete;

   if not (LResponse.StatusCode in [201, 204]) then
      raise Exception.Create(LResponse.Content);
   {$endregion'}

end;

procedure TeasyServicesLancamento.prc_Gravar(AControle: Integer);
var
   LResponse: IResponse;

begin
   {$region  'prc_Gravar'}
   Request
     .Token('bearer ' + TSession.GetInstance.Token.Access)
     .ClearBody
           {$IFDEF MSWINDOWS}
        .BaseURL(tconnection.fnc_BaseUrl)
           {$ELSE}
        .BaseURL('http://141.11.128.7:3001')
           {$ENDIF}
     .Resource('lancamentos/post')
     .AddBody(mtCadastro.ToJSONObject)
     .Accept('application/json')
     .Adapters(TDataSetSerializeAdapter.New(mtCadastro));

   if (AControle = 1) then
     LResponse := Request.ResourceSuffix(mtCadastro.FieldByName('id').AsString)
     .Put

   else
     LResponse := Request.ResourceSuffix(EmptyStr)
     .Post;

   if not (LResponse.StatusCode in [201, 204]) then
      raise Exception.Create(LResponse.Content);
   {$endregion'}

end;

procedure TeasyServicesLancamento.prc_ListarLancamentoId(const AId: String);

var
   LResponse: IResponse;

begin
   {$region 'prc_ListarLancamentoId'}
   mtPesquisa.DisableControls;
   try
      LResponse := Request
        .Token('bearer ' + TSession.GetInstance.Token.Access)
        .ResourceSuffix(EmptyStr)
           {$IFDEF MSWINDOWS}
        .BaseURL(tconnection.fnc_BaseUrl)
           {$ELSE}
        .BaseURL('http://141.11.128.7:3001')
           {$ENDIF}
        .Resource('lancamentos' +'/'+ AId +'/get')
        .Get;

      if (LResponse.StatusCode <> 200) then
         raise Exception.Create(LResponse.Content);

      if (mtPesquisa.Active) then
         mtPesquisa.EmptyDataSet;

   finally
      mtPesquisa.EnableControls;

   end;
  {$endregion}

end;

procedure TeasyServicesLancamento.prc_ListarLancamentosCategoria;
var
  LResponse: IResponse;

begin
   {$region 'prc_ListarLancamentosCategoria'}
   mtAux.DisableControls;
   try
      LResponse := Request
        .ResourceSuffix(EmptyStr)
           {$IFDEF MSWINDOWS}
        .BaseURL(tconnection.fnc_BaseUrl)
           {$ELSE}
        .BaseURL('http://141.11.128.7:3001')
           {$ENDIF}
        .Resource('lancamentos/categoria/get')
        .Get;

      if (LResponse.StatusCode <> 200) then
         raise Exception.Create(LResponse.Content);

      if (mtAux.Active) then
         mtAux.EmptyDataSet;

      mtAux.LoadFromJSON(LResponse.JSONValue.GetValue<TJSONArray>('data'), False);

      Request
        .ClearParams
        .AddParam('0', EmptyStr);

   finally
    mtAux.EnableControls;

   end;
  {$endregion'}

end;

end.


