Unit EndGameUnit;

Interface

Uses
    Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
    System.Classes, Vcl.Graphics,
    Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Imaging.Pngimage, Vcl.ExtCtrls,
    Vcl.StdCtrls, MovesUnit;

Type
    TGameEndForm = Class(TForm)
        LbResult: TLabel;
        Label1: TLabel;
        Image1: TImage;
        BtnNewGame: TButton;
        BtnClose: TButton;
        Procedure ChangeResCaption(Color: TColors);
        Procedure BtnNewGameClick(Sender: TObject);
        Procedure BtnCloseClick(Sender: TObject);
        Procedure FormShow(Sender: TObject);
        Function FormHelp(Command: Word; Data: THelpEventData;
            Var CallHelp: Boolean): Boolean;
    Private
        { Private declarations }
    Public
        { Public declarations }
    End;

Var
    GameEndForm: TGameEndForm;

Implementation

Uses
    MainUnit;

{$R *.dfm}

Procedure TGameEndForm.BtnCloseClick(Sender: TObject);
Begin
    MainForm.Close;
    Close;
End;

Procedure TGameEndForm.BtnNewGameClick(Sender: TObject);
Begin
    MainForm.Initialize();
    Close;
End;

Procedure TGameEndForm.ChangeResCaption(Color: TColors);
Var
    S: String;
Begin
    S := 'Выиграли ';
    Case Color Of
        CWhite:
            S := S + 'Черные';
        CBlack:
            S := S + 'Белые';
    End;
    LbResult.Caption := S;
End;

Function TGameEndForm.FormHelp(Command: Word; Data: THelpEventData;
    Var CallHelp: Boolean): Boolean;
Begin
    CallHelp := False;
End;

Procedure TGameEndForm.FormShow(Sender: TObject);
Begin
    LbResult.BringToFront;
    Label1.BringToFront;
End;

End.
