unit easy.providers.ajuda;

interface

uses
   System.Classes,
   System.SysUtils,
   System.JSON;

type
   IAppService = interface
      ['{E768D8A2-8B48-450D-8B80-167DEB197DD1}']

        function Upload(aFileName, aName: String; aFaile: TStream): String;
        function Download(aFileName, aName: String; var aFaile: TMemoryStream): String;
        function Listar: String;
        function Path(aName: String): String;
   end;

   TAppService = class(TInterfacedObject, IAppService)

      private
        { private declarations }
        function GetDir(aName: String): String;

      public
        { public declarations }

        constructor Create;
        destructor Destroy; override;
        class function New: IAppService;

        function Upload(aFileName, aName: String; aFaile: TStream): String;
        function Download(aFileName, aName: String; var aFaile: TMemoryStream): String;
        function Listar: String;
        function Path(aName: String): String;

   end;


implementation

{ TAppService }

constructor TAppService.Create;
begin
//
end;

destructor TAppService.Destroy;
begin

  inherited;
end;

function TAppService.Download(aFileName, aName: String;
  var aFaile: TMemoryStream): String;

var
   LJSONObject: TJSONObject;

begin
   {$region 'Download'}
   LJSONObject := TJSONObject.Create;
   try
      try
         if (aFileName.Trim.IsEmpty) then
            raise Exception.Create('File name not found');

         if (Not(Assigned(aFaile)) ) then
            raise Exception.Create('Stream invalid');

         aFaile.LoadFromFile(Format('%s/%s', [GetDir(aName), aFileName]));

         LJSONObject.AddPair('success', TJSONBool.Create(True));
         LJSONObject.AddPair('message', TJSONString.Create('Enviado com sucesso'));
         Result := LJSONObject.ToJSON;

      except
         on E: Exception do
         begin
            LJSONObject.AddPair('success', TJSONBool.Create(False));
            LJSONObject.AddPair('message', TJSONString.Create(E.message));
            Result := LJSONObject.ToJSON;
         end;

      end;

   finally
      FreeAndNil(LJSONObject);
   end;
   {$endregion}


end;

function TAppService.GetDir(aName: String): String;

const
   _DIRECTORY = 'download';

begin
   {$region 'GetDir'}

   try
      Result := Format('%s%s', [ExtractFilePath(ParamStr(0)), _DIRECTORY+'\'+aName]);

      if (Not(DirectoryExists(Result)) ) then
         ForceDirectories(Result);

   except on
     E: exception do
        raise Exception.Create(E.message);

   end;
   {$endregion}

end;

function TAppService.Listar: String;

var
   LJSONObject: TJSONObject;
   LJsonArray: TJSONArray;
   LFile: String;
   LSearch: TSearchRec;
begin
   {$region 'listar'}
   LJSONObject := TJSONObject.Create;
   try

      try
         LJsonArray := TJSONArray.Create;
        // LFile := (Format('%s/*', [GetDir]));

         if (FindFirst(LFile, faArchive, LSearch) = 0)  then
         begin
            repeat
               LJsonArray.Add(LSearch.Name);
            until(FindNext(LSearch) <> 0);

            FindClose(LSearch);
         end;

         LJSONObject.AddPair('success', TJSONBool.Create(True));
         LJSONObject.AddPair('data', LJsonArray);
         Result := LJSONObject.ToJSON;

         except
         on E: Exception do
         begin
            if Assigned (LJsonArray) then
               LJsonArray.Free;

            LJSONObject.AddPair('success', TJSONBool.Create(False));
            LJSONObject.AddPair('message', TJSONString.Create(E.message));
            Result := LJSONObject.ToJSON;
         end;

      end;
   finally

      FreeAndNil(LJSONObject);

   end;
   {$endregion}


end;

class function TAppService.New: IAppService;
begin
   Result := Self.Create;

end;

function TAppService.Path(aName: String): String;
begin
   Result := Format('%s/', [GetDir(aName)]);

end;

function TAppService.Upload(aFileName, aName: String; aFaile: TStream): String;

var
   LStream: TMemoryStream;
   LJSONObject: TJSONObject;

begin
   {$region 'Upload'}
   LJSONObject := TJSONObject.Create;
   try

      try
         if (aFileName.Trim.IsEmpty) then
            raise Exception.Create('File name not found');

         if Not Assigned(aFaile) and Not(aFaile.Size > 0) then
            raise Exception.Create('File invalid');

         LStream := TMemoryStream.Create;
         try
            aFaile.Position := 0;
            LStream.LoadFromStream(aFaile);

            LStream.SaveToFile(Format('%s/%s', [GetDir(aName), aFileName]) );
            LJSONObject.AddPair('success', TJSONBool.Create(True));
            LJSONObject.AddPair('message', TJSONString.Create('Recebido com sucesso'));
            Result := LJSONObject.ToJSON;

         finally
            FreeAndNil(LStream);
         end;
      except
         on E: Exception do
         begin
            LJSONObject.AddPair('success', TJSONBool.Create(False));
            LJSONObject.AddPair('message', TJSONString.Create(E.message));
            Result := LJSONObject.ToJSON;
         end;

      end;

   finally
      FreeAndNil(LJSONObject);

   end;
   {$endregion}

end;

end.
