unit easy.controller.ajuda;

interface

uses
   System.Classes,
   System.SysUtils,
   Horse,
   easy.providers.ajuda;

type
   TAppRouter = class

   public
      { public declarations }
      class procedure Load();
   end;

implementation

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

   {$region 'download'}
   THorse.Get('/download',
   procedure (aReq: THorseRequest; aRes: THorseResponse)
      var
         LStream: TMemoryStream;
         LResult: String;
   begin
      LStream := TMemoryStream.Create;
      LResult := TAppService.New
                            .Download(aReq.Headers.Field('x-filename').AsString,
                                      aReq.Headers.Field('x-nome').AsString,
                                      LStream);


      aRes.AddHeader('x-result', LResult);
      aRes.ContentType('application/octet-stream')
          .Send<TStream>(LStream);
   end);
   {$endregion}

  end;


end.
