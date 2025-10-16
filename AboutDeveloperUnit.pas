Unit AboutDeveloperUnit;

Interface

Uses
    Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
    System.Classes, Vcl.Graphics,
    Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

Type
    TAboutDeveloperForm = Class(TForm)
        LbDeveloper: TLabel;
        BtnClose: TButton;
        Function FormHelp(Command: Word; Data: THelpEventData;
            Var CallHelp: Boolean): Boolean;
        Procedure BtnCloseClick(Sender: TObject);
    Private
        { Private declarations }
    Public
        { Public declarations }
    End;

Var
    AboutDeveloperForm: TAboutDeveloperForm;

Implementation

{$R *.dfm}

Procedure TAboutDeveloperForm.BtnCloseClick(Sender: TObject);
Begin
    Close;
End;

Function TAboutDeveloperForm.FormHelp(Command: Word; Data: THelpEventData;
    Var CallHelp: Boolean): Boolean;
Begin
    CallHelp := False;
End;

End.
