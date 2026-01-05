unit easy.services.categoria;

interface

uses
  System.SysUtils, System.Classes, Services.Base.Cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, DataSet.Serialize.Adapter.RESTRequest4D;

type
  TeasyServicesCategoria = class(TSevicesBaseCadastro)
    mtCadastroid: TLargeintField;
    mtCadastroid_usuario: TLargeintField;
    mtCadastrodescricao: TWideStringField;
    mtPesquisaid: TLargeintField;
    mtPesquisaid_usuario: TLargeintField;
    mtPesquisadescricao: TWideStringField;
  private
    { Private declarations }
    LUrl: String;

  public
    { Public declarations }
    procedure ListarRegistro; virtual;
    procedure prc_Gravar(AControle: Integer); virtual;
    procedure prc_Excluir(AId: string); virtual;
    procedure prc_ListarCategoriaId(AId: string); virtual;

  end;

var
  easyServicesCategoria: TeasyServicesCategoria;

implementation

uses
   RESTRequest4D,
   DataSet.Serialize,
   System.JSON,
   DAO.Connection,
   Providers.Session;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyServicesCategoria }

procedure TeasyServicesCategoria.ListarRegistro;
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
        .Resource('categorias/get')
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

procedure TeasyServicesCategoria.prc_Excluir(AId: string);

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
     .Resource('categorias')
               .AddBody(mtCadastro.ToJSONObject);
   LResponse := Request.ResourceSuffix(AId).Delete;

   if not (LResponse.StatusCode in [201, 204]) then
      raise Exception.Create(LResponse.Content);
   {$endregion'}

end;

procedure TeasyServicesCategoria.prc_Gravar(AControle: Integer);

var
   LResponse: IResponse;

begin
   {$region  'prc_Gravar'}
   LUrl := tconnection.fnc_BaseUrl;
   Request
     .Token('bearer ' + TSession.GetInstance.Token.Access)
     .ClearBody
        {$IFDEF MSWINDOWS}
     .BaseURL(LUrl)
        {$ELSE}
     .BaseURL('http://141.11.128.7:3001')
        {$ENDIF}
     .Resource('categorias')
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

procedure TeasyServicesCategoria.prc_ListarCategoriaId(AId: string);
var
   LResponse: IResponse;

begin
   {$region 'prc_ListarCategoriaId'}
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
        .Resource('categorias' +'/'+ AId +'/get')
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

end.
