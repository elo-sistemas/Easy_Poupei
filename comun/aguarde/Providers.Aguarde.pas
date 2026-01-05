unit Providers.Aguarde;

interface

uses System.SysUtils, System.Classes, Providers.Aguarde.Frame, FMX.Forms,
  FMX.Types {$IFDEF MSWINDOWS},  Vcl.Dialogs {$ENDIF};

type
  TAguarde = class
  private

  public
    class procedure Aguardar(const AProc: TProc);
    class procedure ThreadEnd(Sender: TObject);

  end;

implementation


class procedure TAguarde.Aguardar(const AProc: TProc);
var
  LFrame: TFrameAguarde;
begin
  LFrame := TFrameAguarde.Create(Screen.ActiveForm);
  LFrame.Align := TAlignLayout.Contents;
  LFrame.Parent := Screen.ActiveForm;
  Screen.ActiveForm.AddObject(LFrame);
  LFrame.BringToFront;
  TThread.CreateAnonymousThread(
    procedure
    begin
      try
        AProc;
      finally
        TThread.Synchronize(TThread.Current,
          procedure
          begin
            LFrame.Owner.RemoveComponent(LFrame);
            LFrame.DisposeOf;
          end);
      end;
    end).Start;
end;

class procedure TAguarde.ThreadEnd(Sender: TObject);
begin
  TThread.CheckTerminated;

end;

end.
