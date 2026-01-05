unit easy.controller.categoria;

interface

procedure Registry;

implementation

uses
  Horse,
  easy.providers.categoria,
  DataSet.Serialize,
  Data.DB,
  System.Classes,
  System.JSON;


procedure CadastrarCategoria(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LCategoria: TJSONObject;
   LService: TeasyProvidersCategoria;
begin
   {$region 'CadastrarCategoria'}
   LService := TeasyProvidersCategoria.Create;
   try
      LCategoria := Req.Body<TJSONObject>;
      if LService.Append(LCategoria) then
         Res.Send(LService.qryCadastro.ToJSONObject()).Status(THTTPStatus.Created);
   finally
      LService.Free;

   end;
   {$endregion}

end;

procedure AlterarCategoria(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LCategoria: TJSONObject;
   LService: TeasyProvidersCategoria;
   LIdCategoria: string;
begin
   {$region 'AlterarCategoria'}
   LService := TeasyProvidersCategoria.Create;
   try
      LIdCategoria := Req.Params.Items['id'];
      if LService.GetById(LIdCategoria).IsEmpty then
         raise EHorseException.New.Error('Categoria não cadastrada').Status(THTTPStatus.BadRequest);
      LCategoria := Req.Body<TJSONObject>;
      if LService.Update(LCategoria) then
         Res.Status(THTTPStatus.NoContent);
   finally
      LService.Free;

   end;
   {$endregion'}

end;

procedure ListarCategorias(Req: THorseRequest; Res: THorseResponse; Next: TProc);

var
   LRetorno: TJSONObject;
   LService: TeasyProvidersCategoria;
begin
   {$region 'ListarCategorias'}
   LService := TeasyProvidersCategoria.Create;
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

procedure ListarCategoriaID(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdCategoria: string;
   LService: TeasyProvidersCategoria;
begin
   {$region 'ListarCategoriaID'}
   LService := TeasyProvidersCategoria.Create;
   try
      LIdCategoria := Req.Params.Items['id'];
      if LService.GetById(LIdCategoria).IsEmpty then
         raise EHorseException.New.Error('Categoria não informada').Status(THTTPStatus.BadRequest);

      Res.Send(LService.qryCadastro.TOJSONObject());

   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure ExcluirCategoria(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdCategoria: string;

   LService: TeasyProvidersCategoria;
begin
   {$region 'ExcluirCategoria'}
   LService := TeasyProvidersCategoria.Create;
   try
      LIdCategoria := Req.Params.Items['id'];

      if LService.GetById(LIdCategoria).IsEmpty then
         raise EHorseException.New.Error('Categoria não informada').Status(THTTPStatus.BadRequest);

      if (LService.Delete) then
         Res.Status(THTTPStatus.NoContent);

   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure Registry;
begin
   THorse.Post('/categorias', CadastrarCategoria);
   THorse.Put('/categorias/:id', AlterarCategoria);
   THorse.Get('/categorias/get/', ListarCategorias);
   THorse.Get('/categorias/:id/get', ListarCategoriaID);
   THorse.Delete('/categorias/:id/', ExcluirCategoria);

end;

end.
