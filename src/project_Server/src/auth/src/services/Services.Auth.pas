unit Services.Auth;

interface

uses
  System.SysUtils, System.Classes, Providers.Connection, FireDAC.Stan.Intf,
  FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.ConsoleUI.Wait, Data.DB,
  FireDAC.Comp.Client, FireDAC.VCLUI.Wait, FireDAC.Stan.Param, FireDAC.DatS,
  FireDAC.DApt.Intf, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Phys.PG,
  FireDAC.Phys.PGDef;

type
  TServiceAuth = class(TProvidersConnection)
    qryLogin: TFDQuery;
    qryLoginid: TLargeintField;
    qryLoginsenha: TWideStringField;
  private
    { Private declarations }
  public
    { Public declarations }
    function PermitirAcesso(const AUsuario, ASenha: string): Boolean;
    function RetornarID(const AUsuario: string): Integer;

  end;

var
  ServiceAuth: TServiceAuth;

implementation

uses
  BCrypt;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{ TServiceAuth }

function TServiceAuth.PermitirAcesso(const AUsuario, ASenha: string): Boolean;
begin
   qryLogin.Close;
   qryLogin.ParamByName('email').AsString := AUsuario;
   qryLogin.Open();

   if qryLogin.IsEmpty then
      Exit(False);

   Result := TBCrypt.CompareHash(ASenha, qryLoginsenha.AsString);
end;

function TServiceAuth.RetornarID(const AUsuario: string): Integer;
begin
   qryLogin.ParamByName('email').AsString := AUsuario;
   qryLogin.Open();

   if qryLogin.IsEmpty then
   begin
      Result := 0;
      Exit;
   end

   else
      Result := qryLogin.FieldByName('id').AsInteger;
end;

end.
