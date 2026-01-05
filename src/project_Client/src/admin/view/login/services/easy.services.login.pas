unit easy.services.login;

interface

uses
  System.SysUtils, System.Classes, Services.Base.Cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS,
  FireDAC.Phys.Intf, FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, DataSet.Serialize.Adapter.RESTRequest4D, REST.Types,
  REST.Client, REST.Authenticator.Basic, Data.Bind.Components,
  Data.Bind.ObjectScope;

type
  TeasyServicesLogin = class(TSevicesBaseCadastro)
    mtCadastroid: TLargeintField;
    mtCadastronome: TWideStringField;
    mtCadastrologin: TWideStringField;
    mtCadastrosenha: TWideStringField;
    mtCadastroemail: TWideStringField;
    mtPesquisaid: TLargeintField;
    mtPesquisanome: TWideStringField;
    mtPesquisalogin: TWideStringField;
    mtPesquisastatus: TSmallintField;
    mtPesquisaemail: TWideStringField;
    mtCadastroconfirmar_senha: TWideStringField;
    mtPesquisadata_cadastro: TDateField;
    mtPesquisadata_cancelamento: TDateField;
    mtCadastrostatus: TSmallintField;
  private
    { Private declarations }

    local,
    LUrl: String;

  public
    { Public declarations }
    procedure prc_Gravar(AControle: Integer); virtual;
    procedure prc_Login(Const AUsername, APassword: String);
    procedure RetornaIDUsuario(Const AUserEmail: String; out AId: String);
    procedure ListarRegistro; virtual;
    procedure GetFile; virtual;

  end;

  const _DOWNLOAD = 'download';

var
  easyServicesLogin: TeasyServicesLogin;

implementation

uses
   RESTRequest4D,
   DataSet.Serialize,
   System.JSON,
   DAO.Connection,
   Providers.Session,

   System.IOUtils,
   IdeaL.Lib.Utils,
   IdeaL.Lib.PDFViewer,
   IdeaL.Lib.Android.Permissions, FMX.Dialogs;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyServicesCadastro }


procedure TeasyServicesLogin.GetFile;

var
   LarqStream: TMemoryStream;
   LarqLocal : string;
   LResponse: IResponse;
   LNomeArquivo: string;

begin
   {$region 'GetFile'}

   LNomeArquivo := 'leiame.pdf';
   {$IFDEF MSWINDOWS}
   LarqLocal := GetCurrentDir + '\leiame.pdf';
   {$ELSE}
   LarqLocal :=  TPath.Combine(TPath.GetDownloadsPath, 'leiame.pdf');
   {$ENDIF}

   mtPesquisa.DisableControls;
   LResponse := Request
     .ResourceSuffix(EmptyStr)
         {$IFDEF MSWINDOWS}
      .BaseURL('http://141.11.128.7:3001/getfile?arquivo=' + LNomeArquivo)
         {$ELSE}
     .BaseURL('http://141.11.128.7:3001/getfile?arquivo=' + LNomeArquivo)
         {$ENDIF}
     .Get;

   if LResponse.StatusCode <> 200 then
      raise Exception.Create('Erro ao baixar o arquivo: ' + LResponse.Content)

   else
   begin
      try
         LarqStream := TMemoryStream.Create;
         LarqStream.Write(LResponse.RawBytes[0], Length(LResponse.RawBytes));
         LarqStream.Position := 0;
         LarqStream.SaveToFile(LarqLocal);

      finally
         LarqStream.DisposeOf;

      end;

   end;
   {$endregion'}

end;

procedure TeasyServicesLogin.ListarRegistro;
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
        .Resource('usuarios/get')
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

procedure TeasyServicesLogin.prc_Gravar(AControle: Integer);

var
   LResponse: IResponse;
begin
   {$region  'prc_Gravar'}
   LUrl := TConnection.fnc_BaseUrl;

   Request
     .Token('bearer ' + TSession.GetInstance.Token.Access)
     .ClearBody
        {$IFDEF MSWINDOWS}
     .BaseURL(LUrl)
        {$ELSE}
     .BaseURL('http://141.11.128.7:3001')
        {$ENDIF}
     .Resource('usuarios')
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

procedure TeasyServicesLogin.prc_Login(const AUsername, APassword: String);

var
   LJSON: TJSONObject;
   LResponse: IResponse;
begin
   {$region 'prc_Login'}
   LJSON := TJSONObject.Create;
   LJSON.AddPair('username', AUsername);
   LJSON.AddPair('password', APassword);

    {$IFDEF MSWINDOWS}
   LResponse := TRequest.New.BaseURL(TConnection.fnc_BaseUrlLogin)
    {$ELSE}
   LResponse := TRequest.New.BaseURL('http://141.11.128.7:8000')
   {$ENDIF}
                        .Resource('usuarios/login')
                        .AddBody(LJSON)
                        .Accept('application/json')
                        .Post;

  if (LResponse.StatusCode <> 200) then
    raise Exception.Create(LResponse.JSONValue.GetValue<string>('error') );

  TSession.GetInstance.Token.Access  := LResponse.JSONValue.GetValue<string>('access');
  TSession.GetInstance.Token.Refresh := LResponse.JSONValue.GetValue<string>('refresh');
  {$endregion'}

end;

procedure TeasyServicesLogin.RetornaIDUsuario(const AUserEmail: String;
  out AId: String);

var
   LResponse: IResponse;

begin
   {$region 'RetornaIDUsuario'}
   LUrl := TConnection.fnc_BaseUrlLogin;

   mtPesquisa.DisableControls;
   try
      {$IFDEF MSWINDOWS}
      LResponse := TRequest.New.BaseURL(LUrl)

       {$ELSE}
      LResponse := TRequest.New.BaseURL('http://141.11.128.7:8000')
      {$ENDIF}
                           .Resource('/usuarios' +'/'+ AUserEmail)
                           .Post;

      if (LResponse.StatusCode = 404) then //not found
      begin
        AId := '0';
        Exit;
      end

      else
         AId := LResponse.JSONValue.GetValue<string>('id');
   finally
      mtPesquisa.EnableControls;

   end;
   {$endregion}

end;

end.
