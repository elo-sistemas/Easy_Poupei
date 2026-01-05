unit easy.services.config;

interface

uses
  System.SysUtils, System.Classes, Services.Base.Cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,  DataSet.Serialize.Adapter.RESTRequest4D;

type
  TeasyServicesConfig = class(TSevicesBaseCadastro)
    mtCadastroid: TLargeintField;
    mtCadastroid_usuario: TLargeintField;
    mtCadastrobiometria: TLargeintField;
    mtPesquisaid: TLargeintField;
    mtPesquisaid_usuario: TLargeintField;
    mtPesquisabiometria: TLargeintField;
    mtPesquisaid_serial: TWideStringField;
    mtCadastroid_serial: TWideStringField;
  private
    { Private declarations }
  public
    { Public declarations }

    procedure ListarRegistro; virtual;
    procedure prc_Gravar(AControle: Integer); virtual;

  end;

var
  easyServicesConfig: TeasyServicesConfig;

implementation

uses
   RESTRequest4D,
   DataSet.Serialize,
   System.JSON,
   DAO.Connection,
   Providers.Session;


{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyServicesCONFIG }

procedure TeasyServicesConfig.ListarRegistro;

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
        .Resource('config/get')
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

procedure TeasyServicesConfig.prc_Gravar(AControle: Integer);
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
     .Resource('config')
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

end.
