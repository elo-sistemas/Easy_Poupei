unit providers.cadastro;

interface

uses
  System.SysUtils, System.Classes, Providers.Connection, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.ConsoleUI.Wait, Data.DB,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt, FireDAC.Comp.DataSet, System.JSON, System.Generics.Collections,
  FireDAC.VCLUI.Wait, FireDAC.FMXUI.Wait, DataSet.Serialize, FireDAC.Phys.PGDef,
  FireDAC.Phys.PG;

type
  TProvidersCadastro = class(TProvidersConnection)
    qryPesquisa: TFDQuery;
    qryRecordCount: TFDQuery;
    qryCadastro: TFDQuery;
  private
    { Private declarations }
  public
    { Public declarations }
    constructor Create; reintroduce;
    function Append(const AJson: TJSONObject): boolean; virtual;
    function Update(const AJson: TJSONObject): boolean; virtual;
    function Delete: boolean; virtual;
    function ListAll(const AParams: TDictionary<string, string>): TFDQuery; virtual;
    function GetById(const AId: string): TFDQuery; virtual;
    function GetRecordCount: Int64; virtual;

  end;

var
  ProvidersCadastro: TProvidersCadastro;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TProvidersCadastro }

function TProvidersCadastro.Append(const AJson: TJSONObject): boolean;
begin
   qryCadastro.SQL.ADD(' where 1<>1 ');
   qryCadastro.Open();
   qryCadastro.LoadFromJSON(AJson, false);
   Result := qryCadastro.ApplyUpdates(0)=0;

end;

constructor TProvidersCadastro.Create;
begin
   inherited Create(nil);

end;

function TProvidersCadastro.Delete: boolean;
begin
   qryCadastro.Delete;
   Result := qryCadastro.ApplyUpdates(0)=0;

end;

function TProvidersCadastro.GetById(const AId: string): TFDQuery;
begin
   qryCadastro.SQL.Add(' where id =:id'); //para evitar SQL Injection
   qryCadastro.ParamByName('id').AsLargeInt := AId.ToInt64;
   qryCadastro.Open();
   Result := qryCadastro;

end;

function TProvidersCadastro.GetRecordCount: Int64;
begin
   qryRecordCount.Open();
   Result := qryRecordCount.FieldByName('count').AsLargeInt;

end;

function TProvidersCadastro.ListAll(
  const AParams: TDictionary<string, string>): TFDQuery;
begin
   if AParams.ContainsKey('limit') then
   begin
      qryPesquisa.FetchOptions.RecsMax := StrToIntDef(AParams.Items['limit'], 50);
      qryPesquisa.FetchOptions.RowsetSize := StrToIntDef(AParams.Items['limit'], 50);
   end;

   if AParams.ContainsKey('offset') then
      qryPesquisa.FetchOptions.RecsSkip := StrToIntDef(AParams.Items['offset'], 0);

   qryPesquisa.Open();

   Result := qryPesquisa;

end;

function TProvidersCadastro.Update(const AJson: TJSONObject): boolean;
begin
   qryCadastro.MergeFromJSONObject(AJson, false);
   Result := qryCadastro.ApplyUpdates(0)=0;

end;

end.
