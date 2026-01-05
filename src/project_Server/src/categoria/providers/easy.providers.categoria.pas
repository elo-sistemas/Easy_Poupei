unit easy.providers.categoria;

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
  TeasyProvidersCategoria = class(TProvidersCadastro)
    qryCadastroid: TLargeintField;
    qryCadastroid_usuario: TLargeintField;
    qryCadastrodescricao: TWideStringField;
    qryRecordCountcount: TLargeintField;
    qryPesquisaid: TLargeintField;
    qryPesquisaid_usuario: TLargeintField;
    qryPesquisadescricao: TWideStringField;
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
  easyProvidersCategoria: TeasyProvidersCategoria;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyProvidersCategoria }

function TeasyProvidersCategoria.Append(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Append(AJson);

end;

function TeasyProvidersCategoria.GetById(const AId: string): TFDQuery;
begin
   Result := inherited GetById(AId);

end;

function TeasyProvidersCategoria.ListAll(
  const AParams: TDictionary<string, string>): TFDQuery;
begin
   {$region 'ListAll'}
   if AParams.ContainsKey('id_usuario') then
   begin
      if AParams.ContainsKey('id_categoria') then
      begin
         qryPesquisa.SQL.Add(' and id =:id_categoria');
         qryPesquisa.ParamByName('id_usuario').AsLargeInt   := AParams.Items['id_usuario'].ToInt64;
         qryPesquisa.ParamByName('id_categoria').AsLargeInt := AParams.Items['id_categoria'].ToInt64;

         qryRecordCount.SQL.Add(' and id =:id_categoria');
         qryRecordCount.ParamByName('id_usuario').AsLargeInt   := qryPesquisa.ParamByName('id_usuario').AsLargeInt;
         qryRecordCount.ParamByName('id_categoria').AsLargeInt := qryPesquisa.ParamByName('id_categoria').AsLargeInt;

      end

      else
      begin
         qryPesquisa.ParamByName('id_usuario').AsLargeInt    := AParams.Items['id_usuario'].ToInt64;
         qryRecordCount.ParamByName('id_usuario').AsLargeInt := qryPesquisa.ParamByName('id_usuario').AsLargeInt;
      end;

   end;

   qryPesquisa.SQL.Add('order by id');

   Result := inherited ListAll(AParams);
   {$endregion'}

end;

function TeasyProvidersCategoria.Update(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Update(AJson);

end;

end.
