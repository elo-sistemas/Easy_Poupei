unit easy.controller.config;

interface

procedure Registry;

implementation

uses
  Horse,
  easy.providers.config,
  DataSet.Serialize,
  Data.DB,
  System.Classes,
  System.JSON,
  System.SysUtils,
  Horse.Jhonson,

  System.IOUtils,
  Horse.OctetStream;





procedure CadastrarConfig(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LConfig: TJSONObject;
   LService: TeasyProvidersConfig;
begin
   {$region 'CadastrarConfig'}
   LService := TeasyProvidersConfig.Create;
   try
      LConfig := Req.Body<TJSONObject>;
      if LService.Append(LConfig) then
         Res.Send(LService.qryCadastro.ToJSONObject()).Status(THTTPStatus.Created);
   finally
      LService.Free;

   end;
   {$endregion}

end;

procedure AlterarConfig(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LConfig: TJSONObject;
   LService: TeasyProvidersConfig;
   LIdConfig: string;
begin
   {$region 'AlterarConfig'}
   LService := TeasyProvidersConfig.Create;
   try
      LIdConfig := Req.Params.Items['id'];
      if LService.GetById(LIdConfig).IsEmpty then
         raise EHorseException.New.Error('Configuração não cadastrada').Status(THTTPStatus.BadRequest);

      LConfig := Req.Body<TJSONObject>;
      if LService.Update(LConfig) then
         Res.Status(THTTPStatus.NoContent);
   finally
      LService.Free;

   end;
   {$endregion'}

end;

procedure ListarConfig(Req: THorseRequest; Res: THorseResponse; Next: TProc);

var
   LRetorno: TJSONObject;
   LService: TeasyProvidersConfig;
begin
   {$region 'ListarConfig'}
   LService := TeasyProvidersConfig.Create;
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

procedure GetFile(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
   LFileName,
   LFilePath,
   LFileList: string;

   LArqStream: TFileStream;

   LFiles: TArray<string>;

   LContador: Integer;

begin
  {$region'GetFile'}
   try
      LFileName := Req.Query['arquivo']; // exemplo: teste.pdf

      Writeln('>>> Requisição recebida em /getfile');
      Writeln('Parâmetro arquivo: ' + LFileName);
      Writeln('Diretório atual: ' + GetCurrentDir);

      if LFileName.Trim.IsEmpty then
      begin
         Res.Status(400).Send('Parâmetro "arquivo" é obrigatório.');
         Exit;
      end;

      // Teste para listar os arquivos da pasta, caso arquivo=LISTAR
      if SameText(LFileName, 'listar') then
      begin
         LFiles := TDirectory.GetFiles('C:\elo_Easy\poupei\bin');
         for LContador := 0 to High(LFiles) do
            LFileList := LFileList + LFiles[LContador] + sLineBreak;

         Res.Status(200).Send('Arquivos encontrados:' + sLineBreak + LFileList);
         Exit;

      end;

      // Evita path traversal
      if LFileName.Contains('..') or LFileName.Contains('/') or LFileName.Contains('\') then
      begin
         Res.Status(400).Send('Nome de arquivo inválido.');
         Exit;

      end;

      // Monta caminho completo do arquivo
      LFilePath := TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), LFileName);
      LFilePath := TPath.GetFullPath(LFilePath);

      Writeln('Caminho completo: ' + LFilePath);
      Writeln('FileExists? ' + BoolToStr(FileExists(LFilePath), True));

      if not TDirectory.Exists(TPath.GetDirectoryName(LFilePath)) then
         Writeln('? Diretório não existe: ' + TPath.GetDirectoryName(LFilePath))
      else
         Writeln('? Diretório existe: ' + TPath.GetDirectoryName(LFilePath));

      if FileExists(LFilePath) then
      begin
         LArqStream := TFileStream.Create(LFilePath, fmOpenRead or fmShareDenyWrite);
        // O Horse libera o stream automaticamente após enviar
         Res
          .ContentType('application/pdf')
          .AddHeader('Content-Disposition', 'inline; filename="' + LFileName + '"')
          .Send<TStream>(LArqStream);
         Writeln('? Arquivo enviado: ' + LFilePath);
      end

      else
      begin
         Writeln('? Arquivo não encontrado: ' + LFilePath);
         Res.Status(404).Send('Arquivo não encontrado: ' + LFilePath);
      end;

   except
      on E: Exception do
      begin
        Writeln('Erro interno: ' + E.Message);
        Res.Status(500).Send('Erro interno: ' + E.Message);

      end;

   end;
   {$endregion'}

end;

procedure Registry;
begin
   THorse.Post('/config', CadastrarConfig);
   THorse.Put('/config/:id', AlterarConfig);
   THorse.Get('/config/get/', ListarConfig);
   THorse.Get('/getfile',GetFile);

end;


end.
