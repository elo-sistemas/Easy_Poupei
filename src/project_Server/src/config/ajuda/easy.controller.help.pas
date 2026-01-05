unit easy.controller.help;

interface

uses
   System.Classes,
   System.SysUtils,
   Horse,
   easy.help;

type
   TAppRouter = class

   public
      { public declarations }
      class procedure Load();
   end;


implementation

{ TAppRouter }

class procedure TAppRouter.Load;
begin

   {$region 'listar'}
   THorse.Get('/listar',
   procedure (aReq: THorseRequest; aRes: THorseResponse)
   begin
      aRes.ContentType('application/json')
          .Send(TAppService.New
                           .Listar);
   end);
   {$endregion}

   {$region 'upload'}
   THorse.Post('/upload',
   procedure (aReq: THorseRequest; aRes: THorseResponse)
   begin
      aRes.ContentType('application/pdf')
          .Send(TAppService.New
                           .Upload(aReq.ContentFields.Field('name').AsString,
                                   aReq.ContentFields.Field('nome').AsString,
                                   aReq.ContentFields.Field('file').AsStream));

   end);
   {$endregion}

end;

end.
