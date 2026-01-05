unit Services.Base;

interface

uses
  System.SysUtils, System.Classes, RESTRequest4D, System.Math, Providers.Session,
  DataSet.Serialize, DataSet.Serialize.Config;

type
  TServiceBase = class(TDataModule)
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    FRequest: IRequest;
    FOffSet: Integer;
    FRecordCount: Integer;
    { Private declarations }
  public
    { Public declarations }
    property Request: IRequest read FRequest write FRequest;
    property OffSet: Integer read FOffSet write FOffSet;
    property RecordCount: Integer read FRecordCount write FRecordCount;
    function GetPaginas: Integer;
    function GetPaginaCorrente: Integer;
    function Session: TSession;

  end;

implementation

var
  ServiceBase: TServiceBase;

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

procedure TServiceBase.DataModuleCreate(Sender: TObject);
begin
  FRequest := TRequest.New;

  TDataSetSerializeConfig.GetInstance.CaseNameDefinition      := cndLower;
  TDataSetSerializeConfig.GetInstance.Import.DecimalSeparator := '.';

end;

procedure TServiceBase.DataModuleDestroy(Sender: TObject);
begin
  FRequest := nil;
end;

function TServiceBase.GetPaginaCorrente: Integer;
begin
  Result := Ceil((FOffSet + 6) / 6);
end;

function TServiceBase.GetPaginas: Integer;
begin
  if (FRecordCount = 0) then
     Result := 1
  else
     Result := Ceil(FRecordCount / 6);
end;

function TServiceBase.Session: TSession;
begin
   Result := TSession.GetInstance;
end;

end.
