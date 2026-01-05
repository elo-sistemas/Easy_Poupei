unit easy.providers.config;

interface


uses
  System.SysUtils, System.Classes, providers.cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.FMXUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Phys.PGDef, FireDAC.Phys.PG, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, System.JSON, System.Generics.Collections;

type
  TeasyProvidersConfig = class(TProvidersCadastro)
    qryCadastroid: TLargeintField;
    qryCadastroid_usuario: TLargeintField;
    qryCadastrobiometria: TLargeintField;
    qryRecordCountcount: TLargeintField;
    qryPesquisaid: TLargeintField;
    qryPesquisaid_usuario: TLargeintField;
    qryPesquisabiometria: TLargeintField;
    qryPesquisaid_serial: TWideStringField;
    qryCadastroid_serial: TWideStringField;
  private
    { Private declarations }
  public
    { Public declarations }

    function GetById(const AId: string): TFDQuery; override;
    function Append(const AJson: TJSONObject): Boolean; override;
    function Update(const AJson: TJSONObject): Boolean; override;
    function ListAll(const AParams: TDictionary<string, string>): TFDQuery; override;

  end;

var
  easyProvidersConfig: TeasyProvidersConfig;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyProvidersConfig }

function TeasyProvidersConfig.Append(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Append(AJson);

end;

function TeasyProvidersConfig.GetById(const AId: string): TFDQuery;
begin
   Result := inherited GetById(AId);

end;

function TeasyProvidersConfig.ListAll(
  const AParams: TDictionary<string, string>): TFDQuery;
begin
   {$region 'ListAll'}
   if AParams.ContainsKey('id_usuario') then
   begin
      qryPesquisa.SQL.Add(' where id_usuario =:id_usuario');
      qryRecordCount.SQL.Add(' where id_usuario =:id_usuario');

      qryPesquisa.ParamByName('id_usuario').AsLargeInt    := AParams.Items['id_usuario'].ToInt64;
      qryRecordCount.ParamByName('id_usuario').AsLargeInt := qryPesquisa.ParamByName('id_usuario').AsLargeInt;

   end;

   if AParams.ContainsKey('id_serial') then
   begin
      qryPesquisa.SQL.Add(' where id_serial =:id_serial');
      qryRecordCount.SQL.Add(' where id_serial =:id_serial');

      qryPesquisa.ParamByName('id_serial').AsString    := AParams.Items['id_serial'];
      qryRecordCount.ParamByName('id_serial').AsString := qryPesquisa.ParamByName('id_serial').AsString;

   end;


   qryPesquisa.SQL.Add('order by id');

   Result := inherited ListAll(AParams);
   {$endregion'}

end;

function TeasyProvidersConfig.Update(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Update(AJson);

end;

end.
