unit uBiometricHelper;

interface

uses
  System.SysUtils, FMX.Dialogs;

type
  TBiometriaHelper = class
  public
    class function SuportaBiometria: Boolean;
    class procedure AutenticarBiometria(const AOnSucesso: TProc; const AOnErro: TProc<string>);
  end;

implementation

uses
  Androidapi.Helpers,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Os,
  Androidapi.JNI.GraphicsContentViewText,
  FMX.Platform.Android;


{ TBiometriaHelper }

class function TBiometriaHelper.SuportaBiometria: Boolean;
var
  BiometricManager: JBiometricManager;
begin
  BiometricManager := TJBiometricManager.JavaClass.from(Context);
  Result := BiometricManager.canAuthenticate(TJBiometricManager.JavaClass.BIOMETRIC_STRONG) =
            TJBiometricManager.JavaClass.BIOMETRIC_SUCCESS;
end;

class procedure TBiometriaHelper.AutenticarBiometria(const AOnSucesso: TProc; const AOnErro: TProc<string>);
var
  Executor: JExecutor;
  BiometricPrompt: JBiometricPrompt;
  PromptInfo: JBiometricPrompt_BuildPromptInfo;
  Activity: JActivity;
begin
  if not SuportaBiometria then
  begin
    AOnErro('Biometria não suportada ou não configurada.');
    Exit;
  end;

  Activity := TAndroidHelper.Activity;
  Executor := TJExecutors.JavaClass.newSingleThreadExecutor;

  BiometricPrompt := TJBiometricPrompt.JavaClass.init(Activity, Executor,
    TJBiometricPrompt_AuthenticationCallback.Create(
      procedure(result: JBiometricPrompt_AuthenticationResult)
      begin
        AOnSucesso();
      end,
      procedure(errorCode: Integer; errString: JCharSequence)
      begin
        AOnErro(JStringToString(errString));
      end,
      procedure
      begin
        AOnErro('Autenticação cancelada.');
      end
    ));

  PromptInfo := TJBiometricPrompt_BuildPromptInfo.JavaClass.init
    .setTitle(StringToJString('Autenticação Biométrica'))
    .setSubtitle(StringToJString('Use sua digital ou rosto para continuar'))
    .setNegativeButtonText(StringToJString('Cancelar'))
    .build;

  BiometricPrompt.authenticate(PromptInfo);
end;

end.
