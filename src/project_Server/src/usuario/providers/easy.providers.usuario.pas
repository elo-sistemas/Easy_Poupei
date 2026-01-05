unit easy.providers.usuario;

interface

uses
  System.SysUtils, System.Classes, providers.cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.FMXUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, FireDAC.Phys.PG, FireDAC.Phys.PGDef,
  System.JSON, System.Generics.Collections, FireDAC.VCLUI.Wait;

type
  TeasyProvidersUsuario = class(TProvidersCadastro)
    qryCadastroid: TLargeintField;
    qryCadastronome: TWideStringField;
    qryCadastrologin: TWideStringField;
    qryCadastrosenha: TWideStringField;
    qryCadastroemail: TWideStringField;
    qryRecordCountcount: TLargeintField;
    qryPesquisaid: TLargeintField;
    qryPesquisanome: TWideStringField;
    qryPesquisalogin: TWideStringField;
    qryPesquisastatus: TSmallintField;
    qryPesquisaemail: TWideStringField;
    qryCadastroconfirmar_senha: TWideStringField;
    qryPesquisadata_cadastro: TDateField;
    qryPesquisadata_cancelamento: TDateField;
    procedure qryCadastroBeforePost(DataSet: TDataSet);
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
  easyProvidersUsuario: TeasyProvidersUsuario;

implementation

uses
   BCrypt;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyProvidersUsuario }

function TeasyProvidersUsuario.Append(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Append(AJson);
   qryCadastrosenha.Visible  := False;

end;

function TeasyProvidersUsuario.GetById(const AId: string): TFDQuery;
begin
   Result := inherited GetById(AId);
   qryCadastrosenha.Visible := False;

end;

function TeasyProvidersUsuario.ListAll(
  const AParams: TDictionary<string, string>): TFDQuery;
begin
   {$region 'ListAll'}
   if AParams.ContainsKey('id') then
   begin
      qryPesquisa.SQL.Add('and id = :id');
      qryPesquisa.ParamByName('id').AsLargeInt := AParams.Items['id'].ToInt64;
      qryRecordCount.SQL.Add('and id = :id');
      qryRecordCount.ParamByName('id').AsLargeInt := qryPesquisa.ParamByName('id').AsLargeInt;
   end;

   if AParams.ContainsKey('nome') then
   begin
      qryPesquisa.SQL.Add('and lower(nome) like :nome');
      qryPesquisa.ParamByName('nome').AsString := '%' + AParams.Items['nome'].ToLower + '%';
      qryRecordCount.SQL.Add('and lower(nome) like :nome');
      qryRecordCount.ParamByName('nome').AsString := qryPesquisa.ParamByName('nome').AsString;
   end;

   qryPesquisa.SQL.Add('order by id');

   Result := inherited ListAll(AParams);
   {$endregion'}

end;

procedure TeasyProvidersUsuario.qryCadastroBeforePost(DataSet: TDataSet);
begin
  inherited;
   if (qryCadastrosenha.OldValue <> qryCadastrosenha.NewValue) and
      (Not(qryCadastrosenha.AsString.Trim.IsEmpty)) then
   begin
      qryCadastrosenha.AsString           := TBCrypt.GenerateHash(qryCadastrosenha.AsString);
      qryCadastroconfirmar_senha.AsString := TBCrypt.GenerateHash(qryCadastroconfirmar_senha.AsString);

   end;

end;

function TeasyProvidersUsuario.Update(const AJson: TJSONObject): Boolean;
begin
   qryCadastrosenha.Visible  := True;

   Result := inherited Update(AJson);

end;

end.
