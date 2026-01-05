unit Controllers.Auth;

interface

procedure Registry;

implementation

uses
  Horse,
  System.StrUtils,
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Generics.Collections,
  DateUtils,
  JOSE.Core.JWT,
  Horse.JWT,
  JOSE.Core.Builder,
  Services.Auth,
  DataSet.Serialize;

const
  CHAVE = 'elo_os';

function GetToken(const AIdUsuario: string; const AExpiration: TDateTime): string;
var
  LJWT: TJWT;
begin
  LJWT := TJWT.Create;
  try
    LJWT.Claims.IssuedAt   := Now;
    LJWT.Claims.Expiration := AExpiration;
    LJWT.Claims.Subject    := AIdUsuario;
    Result                 := TJOSE.SHA256CompactToken(CHAVE, LJWT);

  finally
    LJWT.Free;
  end;

end;

procedure EfetuarLogin(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LConteudo,
   LToken: TJSONObject;

   LUsuario,
   LSenha: string;

   LService: TServiceAuth;
begin
   {$region 'EfetuarLogin'}
   LConteudo := Req.Body<TJSONObject>;
   if not LConteudo.TryGetValue<string>('username', LUsuario) then
      raise EHorseException.New.Error('Usuário não informado').Status(THTTPStatus.BadRequest);

   if not LConteudo.TryGetValue<string>('password', LSenha) then
      raise EHorseException.New.Error('Senha não informada').Status(THTTPStatus.BadRequest);

   LService := TServiceAuth.Create(nil);
   try
      if not LService.PermitirAcesso(LUsuario, LSenha) then
         raise EHorseException.New.Error('Usuário não autorizado').Status(THTTPStatus.BadRequest);

      LToken := TJSONObject.Create;
      LToken.AddPair('access', GetToken(LService.qryLoginid.AsString, IncHour(Now)));
      LToken.AddPair('refresh', GetToken(LService.qryLoginid.AsString, IncMonth(Now)));
      Res.Send(LToken);

   finally
    LService.Free;

   end;
   {$endregion'}

end;

procedure RenovarToken(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LSub,
   LToken: string;

begin
   LSub := Req.Session<TJSONObject>.GetValue('sub').Value;
   LToken := GetToken(LSub, IncHour(Now));
   Res.Send(TJSONObject.Create(TJSONPair.Create('access', LToken)));

end;

procedure ObterUsuario(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LIdUsuario: string;
   LService: TServiceAuth;
begin
   {$region 'ObterUsuario'}
   LService := TServiceAuth.Create(nil);
   try
      LIdUsuario := Req.Params.Items['login'];
      if LService.RetornarID(LIdUsuario) = 0 then
         raise EHorseException.New.Error('Usuário não cadastrado').Status(THTTPStatus.BadRequest);

      Res.Send(LService.qryLogin.TOJSONObject());
   finally
      LService.Free;

   end;
   {$endregion}

end;

procedure Registry;
begin
  THorse.Post('/usuarios/login', EfetuarLogin);
  THorse.AddCallback(HorseJWT('elo_os')).Get('/refresh', RenovarToken);
  THorse.Post('/usuarios/:login', ObterUsuario);

end;

end.
