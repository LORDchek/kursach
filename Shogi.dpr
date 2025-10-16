program Shogi;

uses
  Vcl.Forms,
  MainUnit in 'MainUnit.pas' {MainForm},
  MovesUnit in 'MovesUnit.pas',
  Vcl.Themes,
  Vcl.Styles,
  AboutDeveloperUnit in 'AboutDeveloperUnit.pas' {AboutDeveloperForm},
  GameRulesUnit in 'GameRulesUnit.pas' {GameRulesForm},
  EndGameUnit in 'EndGameUnit.pas' {GameEndForm};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Aqua Light Slate');
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TGameEndForm, GameEndForm);
  Application.Run;
end.
