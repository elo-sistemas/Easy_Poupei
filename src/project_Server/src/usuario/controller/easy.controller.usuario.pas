unit easy.controller.usuario;

interface

procedure Registry;

implementation

uses
  Horse,
  easy.providers.usuario,
  DataSet.Serialize,
  Data.DB,
  System.Classes,
  System.JSON;

procedure CadastrarUsuario(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LUsuario: TJSONObject;
   LService: TeasyProvidersUsuario;
begin
   {$region 'CadastrarUsuario'}
   LService := TeasyProvidersUsuario.Create;
   try
      LUsuario := Req.Body<TJSONObject>;
      if LService.Append(LUsuario) then
         Res.Send(LService.qryCadastro.ToJSONObject()).Status(THTTPStatus.Created);
   finally
      LService.Free;

   end;
   {$endregion}

end;

procedure AlterarUsuario(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LUsuario: TJSONObject;
   LService: TeasyProvidersUsuario;
   LIdUsuario: string;
begin
   {$region 'AlterarUsuario'}
   LService := TeasyProvidersUsuario.Create;
   try
      LIdUsuario := Req.Params.Items['id'];
      if LService.GetById(LIdUsuario).IsEmpty then
         raise EHorseException.New.Error('Usuário não cadastrado').Status(THTTPStatus.BadRequest);
      LUsuario := Req.Body<TJSONObject>;
      if LService.Update(LUsuario) then
         Res.Status(THTTPStatus.NoContent);
   finally
      LService.Free;

   end;
   {$endregion'}

end;

procedure ListarUsuarios(Req: THorseRequest; Res: THorseResponse; Next: TProc);

var
   LRetorno: TJSONObject;
   LService: TeasyProvidersUsuario;
begin
   {$region 'ListarUsuarios'}
   LService := TeasyProvidersUsuario.Create;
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

procedure ListarUsuarioID(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdUsuario: string;
   LService: TeasyProvidersUsuario;
begin
   {$region 'ListarUsuarioID'}
   LService := TeasyProvidersUsuario.Create;
   try
      LIdUsuario := Req.Params.Items['id'];
      if LService.GetById(LIdUsuario).IsEmpty then
         raise EHorseException.New.Error('Usuário não informado').Status(THTTPStatus.BadRequest);

      Res.Send(LService.qryCadastro.TOJSONObject());

   finally
    LService.Free;

   end;
   {$endregion'}

end;


procedure Registry;
begin
   THorse.Post('/usuarios', CadastrarUsuario);
   THorse.Put('/usuarios/:id', AlterarUsuario);
   THorse.Get('/usuarios/get/', ListarUsuarios);
   THorse.Get('/usuarios/:id/get', ListarUsuarioID);

end;

end.
