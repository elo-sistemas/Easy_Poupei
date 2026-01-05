unit uSimpleChartFMX;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Math,
  System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Graphics, FMX.Objects, FMX.StdCtrls;

type
  TSimpleChartType = (ctBar, ctPie);

  TSimpleChartItem = record
    Caption: string;
    Value  : Double;
    Color  : TAlphaColor;
  end;

  TSimpleChart = class(TComponent)
  private
    FParent     : TFmxObject;
    FPaintBox   : TPaintBox;
    FItems      : TList<TSimpleChartItem>;
    FChartType  : TSimpleChartType;
    FTitle      : string;
    FTitleColor : TAlphaColor;
    FTitleSize  : Single;
    FLabelSize  : Single;
    FPadding    : TRectF;
    FShowPercent: Boolean;
    FAnimate    : Boolean;
    FAnimTimer  : TTimer;
    FAnimT      : Single; // 0..1

    FAnimStartTick: Int64;
    FAnimDuration : Integer;

    procedure SetParent(const Value: TFmxObject);
    procedure PaintBoxPaint(Sender: TObject; Canvas: TCanvas);
    procedure AnimTimerTick(Sender: TObject);

    function TotalValue: Double;
    function EaseOutCubic(t: Single): Single;
    procedure DrawTitle(Canvas: TCanvas; const R: TRectF);
    procedure DrawBars(Canvas: TCanvas; const R: TRectF);
    procedure DrawPie(Canvas: TCanvas; const R: TRectF);
    function FitText(Canvas: TCanvas; const S: string; MaxW: Single): string;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    // Dados
    procedure Clear;
    procedure AddItem(const ACaption: string; AValue: Double; AColor: TAlphaColor);

    // Aparência / comportamento
    property ChartType : TSimpleChartType read FChartType write FChartType;
    property Title     : string           read FTitle     write FTitle;
    property TitleColor: TAlphaColor      read FTitleColor write FTitleColor;
    property TitleSize : Single           read FTitleSize  write FTitleSize;
    property LabelSize : Single           read FLabelSize  write FLabelSize;
    property Padding   : TRectF           read FPadding    write FPadding;
    property ShowPercent: Boolean         read FShowPercent write FShowPercent;

    // Hospedagem
    property Parent    : TFmxObject       read FParent    write SetParent;

    // Desenho
    procedure Invalidate;

    // Animação (crescimento das barras/fatia)
    property Animate   : Boolean          read FAnimate write FAnimate;
    procedure StartAnimation(DurationMs: Integer = 600);
  end;

implementation

{ TSimpleChart }

constructor TSimpleChart.Create(AOwner: TComponent);
begin
  inherited;
  FItems       := TList<TSimpleChartItem>.Create;
  FChartType   := ctBar;
  FTitle       := '';
  FTitleColor  := TAlphaColors.Darkblue;
  FTitleSize   := 16;
  FLabelSize   := 11;
  FShowPercent := True;
  FPadding     := TRectF.Create(12, 12, 12, 12);
  FAnimate     := False;
  FAnimT       := 1.0;

  FPaintBox := TPaintBox.Create(Self);
  FPaintBox.Stored := False;
  FPaintBox.Align := TAlignLayout.Client;
  FPaintBox.OnPaint := PaintBoxPaint;

  FAnimTimer := TTimer.Create(Self);
  FAnimTimer.Enabled := False;
  FAnimTimer.OnTimer := AnimTimerTick;
end;

destructor TSimpleChart.Destroy;
begin
  FAnimTimer.Enabled := False;
  FItems.Free;
  inherited;
end;

procedure TSimpleChart.SetParent(const Value: TFmxObject);
begin
  if FParent = Value then
    Exit;

  FParent := Value;
  if Assigned(FParent) then
    FParent.AddObject(FPaintBox);
end;

procedure TSimpleChart.Invalidate;
begin
  FPaintBox.Repaint;
end;

procedure TSimpleChart.Clear;
begin
  FItems.Clear;
  Invalidate;
end;

procedure TSimpleChart.AddItem(const ACaption: string; AValue: Double; AColor: TAlphaColor);
var
  It: TSimpleChartItem;
begin
  It.Caption := ACaption;
  It.Value   := AValue;
  It.Color   := AColor;
  FItems.Add(It);
  Invalidate;
end;

function TSimpleChart.TotalValue: Double;
var
  It: TSimpleChartItem;
begin
  Result := 0;
  for It in FItems do
    Result := Result + It.Value;
end;

function TSimpleChart.FitText(Canvas: TCanvas; const S: string; MaxW: Single): string;
var
  W: Single;
  T: string;
begin
  T := S;
  W := Canvas.TextWidth(T);
  if W <= MaxW then
    Exit(T);

  while (Length(T) > 0) and (Canvas.TextWidth(T + '…') > MaxW) do
    Delete(T, Length(T), 1);

  if T <> '' then
    T := T + '…';
  Result := T;
end;

procedure TSimpleChart.DrawTitle(Canvas: TCanvas; const R: TRectF);
var
  L: TPointF;
begin
  if FTitle.Trim = '' then
    Exit;

  Canvas.Font.Size := FTitleSize;
  Canvas.Fill.Color := FTitleColor;
  L := PointF(R.Left + FPadding.Left, R.Top + FPadding.Top);
  Canvas.FillText(RectF(L.X, L.Y, R.Right - FPadding.Right, L.Y + FTitleSize*1.6),
    FTitle, False, 1, [], TTextAlign.Leading, TTextAlign.Center);
end;

procedure TSimpleChart.PaintBoxPaint(Sender: TObject; Canvas: TCanvas);
var
  R: TRectF;
  TopOffset: Single;
begin
  R := FPaintBox.LocalRect;

  // fundo
  Canvas.Clear(TAlphaColors.White);

  // título
  TopOffset := 0;
  if FTitle.Trim <> '' then
  begin
    DrawTitle(Canvas, R);
    TopOffset := FPadding.Top + FTitleSize * 1.8;
  end;

  // área útil do gráfico
  R := RectF(R.Left + FPadding.Left,
             R.Top + TopOffset,
             R.Right - FPadding.Right,
             R.Bottom - FPadding.Bottom);

  case FChartType of
    ctBar: DrawBars(Canvas, R);
    ctPie: DrawPie(Canvas, R);
  end;
end;

function TSimpleChart.EaseOutCubic(t: Single): Single;
begin
  t := EnsureRange(t, 0, 1);
  Result := 1 - Power(1 - t, 3);
end;

procedure TSimpleChart.StartAnimation(DurationMs: Integer);
begin
  if not FAnimate then Exit;

  if DurationMs <= 0 then
  begin
    FAnimT := 1;
    Invalidate;
    Exit;
  end;

  FAnimT := 0;
  FAnimStartTick := TThread.GetTickCount64;
  FAnimDuration := DurationMs;

  FAnimTimer.Interval := 16; // ~60 FPS
  FAnimTimer.Enabled := True;
end;

procedure TSimpleChart.AnimTimerTick(Sender: TObject);
var
  Elapsed: Integer;
  t: Single;
begin
  if not FAnimate then Exit;

  Elapsed := Integer(TThread.GetTickCount64 - FAnimStartTick);
  t := EnsureRange(Elapsed / FAnimDuration, 0, 1);
  FAnimT := t;

  if t >= 1 then
    FAnimTimer.Enabled := False;

  Invalidate;
end;

procedure TSimpleChart.DrawBars(Canvas: TCanvas; const R: TRectF);
var
  Count       : Integer;
  i           : Integer;
  MaxVal      : Double;
  ScaleX      : Single;
  BarH        : Single;
  Gap         : Single;
  Y           : Single;
  It          : TSimpleChartItem;
  LabelStr    : string;
  Perc        : Double;
  tAnim       : Single;
  W           : Single;
  Total       : Double;
  LabelSpace  : Single;
begin
  Count := FItems.Count;
  if Count = 0 then Exit;

  MaxVal := 0;
  for i := 0 to Count - 1 do
    MaxVal := Max(MaxVal, FItems[i].Value);

  if MaxVal <= 0 then Exit;

  Gap  := 6;
  BarH := (R.Height - Gap*(Count+1)) / Count;
  if BarH < 4 then Exit;

  LabelSpace := Min(140, R.Width * 0.35);
  ScaleX := (R.Width - LabelSpace - 10) / MaxVal;
  Y := R.Top + Gap;

  Canvas.Stroke.Kind := TBrushKind.Solid;
  Canvas.Stroke.Thickness := 1;

  Total := TotalValue;
  tAnim := IfThen(FAnimate, EaseOutCubic(FAnimT), 1.0);

  for i := 0 to Count - 1 do
  begin
    It := FItems[i];

    // barra
    W := (It.Value * ScaleX) * tAnim;
    Canvas.Fill.Color := It.Color;
    Canvas.FillRect(RectF(R.Left, Y, R.Left + W, Y + BarH), 4, 4, AllCorners, 1);

    // label
    Canvas.Font.Size := FLabelSize;
    Canvas.Fill.Color := TAlphaColors.Black;

    Perc := 0;
    if (Total > 0) and FShowPercent then
      Perc := (It.Value / Total) * 100;

    if FShowPercent then
      LabelStr := Format('%s - R$ %.2f (%.1f%%)', [It.Caption, It.Value, Perc])
    else
      LabelStr := Format('%s - R$ %.2f', [It.Caption, It.Value]);

    LabelStr := FitText(Canvas, LabelStr, LabelSpace);

    Canvas.FillText(
      RectF(R.Right - LabelSpace, Y, R.Right, Y + BarH),
      LabelStr, False, 1, [],
      TTextAlign.Leading, TTextAlign.Center
    );

    Y := Y + BarH + Gap;
  end;
end;

procedure TSimpleChart.DrawPie(Canvas: TCanvas; const R: TRectF);
var
  cx, cy, radius: Single;
  total, angStart, angEnd, angSpan: Single;
  i: Integer;
  It: TSimpleChartItem;
  Perc: Double;
  midAng, rx, ry: Single;
  lbl: string;
  tAnim: Single;
  bounds: TRectF;
begin
  total := TotalValue;
  if (total <= 0) or (FItems.Count = 0) then Exit;

  radius := Min(R.Width, R.Height) * 0.38;
  cx := R.Left + R.Width * 0.45;
  cy := R.Top + R.Height * 0.55;

  tAnim := IfThen(FAnimate, EaseOutCubic(FAnimT), 1.0);

  angStart := -90;
  for i := 0 to FItems.Count - 1 do
  begin
    It := FItems[i];
    Perc := It.Value / total;
    angSpan := 360 * Perc * tAnim;
    angEnd := angStart + angSpan;

    Canvas.Fill.Color := It.Color;
    Canvas.FillPie(RectF(cx - radius, cy - radius, cx + radius, cy + radius),
                   angStart, angEnd, 1);

    if (Perc > 0.01) then
    begin
      Canvas.Font.Size := FLabelSize;
      Canvas.Fill.Color := TAlphaColors.Black;

      if FShowPercent then
        lbl := Format('%s (%.1f%%)', [It.Caption, Perc*100])
      else
        lbl := It.Caption;

      midAng := DegToRad((angStart + angEnd) * 0.5);
      rx := cx + Cos(midAng) * radius * 0.72;
      ry := cy + Sin(midAng) * radius * 0.72;

      bounds := RectF(rx - 80, ry - 12, rx + 80, ry + 12);
      Canvas.FillText(bounds, lbl, False, 1, [], TTextAlign.Center, TTextAlign.Center);
    end;

    angStart := angEnd;
  end;
end;

end.

