unit easy.providers.lancamento;

interface

uses
  System.Classes, providers.cadastro, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.FMXUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, FireDAC.Phys.PG, FireDAC.Phys.PGDef,
  System.JSON, System.Generics.Collections, FireDAC.VCLUI.Wait;

type
  TeasyProvidersLancamento = class(TProvidersCadastro)
    qryCadastroid: TLargeintField;
    qryCadastroid_usuario: TLargeintField;
    qryCadastroid_categoria: TLargeintField;
    qryCadastrodescricao: TWideStringField;
    qryCadastrovalor: TBCDField;
    qryCadastrotipo: TLargeintField;
    qryCadastrodata_lancamento: TDateField;
    qryPesquisaid: TLargeintField;
    qryPesquisaid_usuario: TLargeintField;
    qryPesquisaid_categoria: TLargeintField;
    qryPesquisadescricao: TWideStringField;
    qryPesquisavalor: TBCDField;
    qryPesquisatipo: TLargeintField;
    qryPesquisadata_lancamento: TDateField;
    qryRecordCountcount: TLargeintField;
    qryPesquisacategoria: TWideStringField;
    qryAux: TFDQuery;
    qryAuxid_categoria: TLargeintField;
    qryAuxtipo: TWideMemoField;
    qryAuxcategoria: TWideStringField;
    qryAuxvalor_lancamento: TFMTBCDField;
  private
    { Private declarations }
  public
    { Public declarations }
    function GetById(const AId: string): TFDQuery; override;
    function Append(const AJson: TJSONObject): Boolean; override;
    function Update(const AJson: TJSONObject): Boolean; override;
    function ListAll(const AParams: TDictionary<string, string>): TFDQuery; override;
    function GetLancamentoCategoria(const AParams: TDictionary<string, string>): TFDQuery;

  end;

var
  easyProvidersLancamento: TeasyProvidersLancamento;

implementation

uses
  System.SysUtils;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

{ TeasyProvidersLancamento }

function TeasyProvidersLancamento.Append(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Append(AJson);

end;

function TeasyProvidersLancamento.GetById(const AId: string): TFDQuery;
begin
   Result := inherited GetById(AId);

end;

function TeasyProvidersLancamento.GetLancamentoCategoria(
  const AParams: TDictionary<string, string>): TFDQuery;

var
  LDataIni,
  LDataFim: TDateTime;
  LFS: TFormatSettings;

begin
   {$region 'GetLancamentoCategoria'}
   if AParams.ContainsKey('id_usuario') then
   begin
      LFS                 := TFormatSettings.Create;
      LFS.DateSeparator   := '-';
      LFS.ShortDateFormat := 'yyyy-mm-dd';

      qryAux.ParamByName('id_usuario').AsLargeInt := AParams.Items['id_usuario'].ToInt64;
      qryAux.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');

      if ( (TryStrToDate(AParams.Items['dataIni'], LDataIni, LFS) and
         (TryStrToDate(AParams.Items['dataFim'], LDataFim, LFS))) ) then
      begin
         qryAux.ParamByName('dataIni').AsDateTime := LDataIni;
         qryAux.ParamByName('dataFim').AsDateTime := LDataFim;

      end;

      qryAux.SQL.Add(' GROUP BY el.id_categoria, ec.descricao, el.tipo ');
      qryAux.SQL.Add(' ORDER BY el.id_categoria                        ');

      qryAux.Open();
      Result := qryAux;

   end;
   {$endregion}

end;

function TeasyProvidersLancamento.ListAll(
  const AParams: TDictionary<string, string>): TFDQuery;

var
  LDataIni,
  LDataFim: TDateTime;
  LFS: TFormatSettings;

begin
   {$region 'ListAll'}
   if AParams.ContainsKey('id_usuario') then
   begin
      LFS                 := TFormatSettings.Create;
      LFS.DateSeparator   := '-';
      LFS.ShortDateFormat := 'yyyy-mm-dd';

      qryPesquisa.ParamByName('id_usuario').AsLargeInt    := AParams.Items['id_usuario'].ToInt64;
      qryRecordCount.ParamByName('id_usuario').AsLargeInt := qryPesquisa.ParamByName('id_usuario').AsLargeInt;

      if AParams.ContainsKey('id_categoria') then
      begin
         qryPesquisa.SQL.Add(' and id =:id_categoria');
         qryPesquisa.ParamByName('id_categoria').AsLargeInt := AParams.Items['id_categoria'].ToInt64;

         qryRecordCount.SQL.Add(' and id =:id_categoria');
         qryRecordCount.ParamByName('id_categoria').AsLargeInt := qryPesquisa.ParamByName('id_categoria').AsLargeInt;

      end

      else
      if AParams.ContainsKey('id') then
      begin
         qryPesquisa.SQL.Add(' and el.id =:id');
         qryPesquisa.ParamByName('id').AsLargeInt    := AParams.Items['id'].ToInt64;

         qryRecordCount.SQL.Add(' and el.id =:id');
         qryRecordCount.ParamByName('id').AsLargeInt := qryPesquisa.ParamByName('id').AsLargeInt;
      end

      else
      if ( (AParams.ContainsKey('7') and (AParams.ContainsKey('dataIni') and (AParams.ContainsKey('dataFim') ))) ) then
      begin
         qryPesquisa.SQL.Add(' and date_trunc(''week'', data_lancamento) = date_trunc(''week'', CURRENT_DATE)');
         qryRecordCount.SQL.Add(' and date_trunc(''week'', data_lancamento) = date_trunc(''week'', CURRENT_DATE)');

         qryPesquisa.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');
         qryRecordCount.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');

         if ( (TryStrToDate(AParams.Items['dataIni'], LDataIni, LFS) and
             (TryStrToDate(AParams.Items['dataFim'], LDataFim, LFS))) ) then
         begin
            qryPesquisa.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryPesquisa.ParamByName('dataFim').AsDateTime    := LDataFim;

            qryRecordCount.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryRecordCount.ParamByName('dataFim').AsDateTime    := LDataFim;

         end;

      end


      else
      if ( (AParams.ContainsKey('15') and (AParams.ContainsKey('dataIni') and (AParams.ContainsKey('dataFim') ))) ) then
      begin
         qryPesquisa.SQL.Add(' AND data_lancamento >= date_trunc(''month'', CURRENT_DATE)');
         qryPesquisa.SQL.Add(' AND data_lancamento < date_trunc(''month'', CURRENT_DATE) + interval ''15 days'' ');

         qryRecordCount.SQL.Add(' AND data_lancamento >= date_trunc(''month'', CURRENT_DATE)');
         qryRecordCount.SQL.Add(' AND data_lancamento < date_trunc(''month'', CURRENT_DATE) + interval ''15 days'' ');

         qryPesquisa.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');
         qryRecordCount.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');

         if ( (TryStrToDate(AParams.Items['dataIni'], LDataIni, LFS) and
             (TryStrToDate(AParams.Items['dataFim'], LDataFim, LFS))) ) then
         begin
            qryPesquisa.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryPesquisa.ParamByName('dataFim').AsDateTime    := LDataFim;

            qryRecordCount.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryRecordCount.ParamByName('dataFim').AsDateTime    := LDataFim;

         end;

      end

      else
      if ( (AParams.ContainsKey('30') and (AParams.ContainsKey('dataIni') and (AParams.ContainsKey('dataFim') ))) ) then
      begin
         qryPesquisa.SQL.Add(' AND data_lancamento >= date_trunc(''month'', CURRENT_DATE) + interval ''15 days''   ');
         qryPesquisa.SQL.Add(' AND data_lancamento < (date_trunc(''month'', CURRENT_DATE) + interval ''1 month'') ');

         qryRecordCount.SQL.Add(' AND data_lancamento >= date_trunc(''month'', CURRENT_DATE) + interval ''15 days''   ');
         qryRecordCount.SQL.Add(' AND data_lancamento < (date_trunc(''month'', CURRENT_DATE) + interval ''1 month'') ');

         qryPesquisa.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');
         qryRecordCount.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');

         if ( (TryStrToDate(AParams.Items['dataIni'], LDataIni, LFS) and
             (TryStrToDate(AParams.Items['dataFim'], LDataFim, LFS))) ) then
         begin
            qryPesquisa.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryPesquisa.ParamByName('dataFim').AsDateTime    := LDataFim;

            qryRecordCount.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryRecordCount.ParamByName('dataFim').AsDateTime    := LDataFim;

         end;

      end

      else
      if ( (AParams.ContainsKey('dataIni') and (AParams.ContainsKey('dataFim'))) ) then
      begin
         qryPesquisa.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');
         qryRecordCount.SQL.Add(' and el.data_lancamento >=:dataIni and el.data_lancamento <=:dataFim');

         if ( (TryStrToDate(AParams.Items['dataIni'], LDataIni, LFS) and
             (TryStrToDate(AParams.Items['dataFim'], LDataFim, LFS))) ) then
         begin
            qryPesquisa.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryPesquisa.ParamByName('dataFim').AsDateTime    := LDataFim;

            qryRecordCount.ParamByName('dataIni').AsDateTime    := LDataIni;
            qryRecordCount.ParamByName('dataFim').AsDateTime    := LDataFim;

         end;

      end;

     qryPesquisa.SQL.Add('order by id');

     Result := inherited ListAll(AParams);

   end;

   {$endregion'}

end;

function TeasyProvidersLancamento.Update(const AJson: TJSONObject): Boolean;
begin
   Result := inherited Update(AJson);

end;

end.
