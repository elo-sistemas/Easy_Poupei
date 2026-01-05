unit easy.controller.lancamento;

interface

procedure Registry;

implementation

uses
  Horse,
  easy.providers.lancamento,
  DataSet.Serialize,
  Data.DB,
  System.Classes,
  System.JSON;

procedure CadastrarLancamento(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdLancamentoa: TJSONObject;
   LService: TeasyProvidersLancamento;
begin
   {$region 'CadastrarLancamento'}
   LService := TeasyProvidersLancamento.Create;
   try
      LIdLancamentoa := Req.Body<TJSONObject>;
      if LService.Append(LIdLancamentoa) then
         Res.Send(LService.qryCadastro.ToJSONObject()).Status(THTTPStatus.Created);
   finally
      LService.Free;

   end;
   {$endregion}

end;

procedure ListarLancamentos(Req: THorseRequest; Res: THorseResponse; Next: TProc);

var
   LRetorno: TJSONObject;
   LService: TeasyProvidersLancamento;
begin
   {$region 'ListarLancamentos'}
   LService := TeasyProvidersLancamento.Create;
   try
      LRetorno := TJSONObject.Create;
      LRetorno.AddPair('data', LService.ListAll(Req.Query.Dictionary).ToJSONArray());
      LRetorno.AddPair('records', TJSONNumber.Create(LService.GetRecordCount));
      Res.Send(LRetorno);
   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure ListarLancamentoID(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdLancamento: string;
   LService: TeasyProvidersLancamento;
begin
   {$region 'ListarLancamentoID'}
   LService := TeasyProvidersLancamento.Create;
   try
      LIdLancamento := Req.Params.Items['id'];
      if LService.GetById(LIdLancamento).IsEmpty then
         raise EHorseException.New.Error('Categoria não informada').Status(THTTPStatus.BadRequest);

      Res.Send(LService.qryCadastro.TOJSONObject());

   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure ExcluirLancamento(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LId: string;

   LService: TeasyProvidersLancamento;
begin
   {$region 'ExcluirLancamento'}
   LService := TeasyProvidersLancamento.Create;
   try
      LId := Req.Params.Items['id'];

      if LService.GetById(LId).IsEmpty then
         raise EHorseException.New.Error('Lançamento não informado').Status(THTTPStatus.BadRequest);

      if (LService.Delete) then
         Res.Status(THTTPStatus.NoContent);

   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure AlterarLancamento(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LCategoria: TJSONObject;
   LService: TeasyProvidersLancamento;
   LIdCategoria: string;
begin
   {$region 'AlterarLancamento'}
   LService := TeasyProvidersLancamento.Create;
   try
      LIdCategoria := Req.Params.Items['id'];
      if LService.GetById(LIdCategoria).IsEmpty then
         raise EHorseException.New.Error('Lançamento não cadastrado').Status(THTTPStatus.BadRequest);
      LCategoria := Req.Body<TJSONObject>;
      if LService.Update(LCategoria) then
         Res.Status(THTTPStatus.NoContent);
   finally
      LService.Free;

   end;
   {$endregion'}

end;


procedure ListarLancamentosCategoria(Req: THorseRequest; Res: THorseResponse; Next: TProc);

var
   LRetorno: TJSONObject;
   LService: TeasyProvidersLancamento;
begin
   {$region 'ListarLancamentosCategoria'}
   LService := TeasyProvidersLancamento.Create;
   try
      LRetorno := TJSONObject.Create;
      LRetorno.AddPair('data', LService.GetLancamentoCategoria(Req.Query.Dictionary).ToJSONArray());
      Res.Send(LRetorno);

   finally
      LService.Free;

   end;
   {$endregion'}

end;

procedure Registry;
begin
   THorse.Post('/lancamentos/post', CadastrarLancamento);
   THorse.Put('/lancamentos/post/:id', AlterarLancamento);
   THorse.Get('/lancamentos/get/', ListarLancamentos);
   THorse.Get('/lancamentos/:id/get', ListarLancamentoID);
   THorse.Delete('/lancamentos/:id/', ExcluirLancamento);
   THorse.Get('/lancamentos/categoria/get/', ListarLancamentosCategoria);


end;

end.
