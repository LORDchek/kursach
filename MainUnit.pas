Unit MainUnit;

Interface

Uses
    Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
    System.Classes, Vcl.Graphics,
    Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Imaging.Pngimage,
    Vcl.StdCtrls, Vcl.Grids, MovesUnit, Vcl.Menus, EndGameUnit,
    AboutDeveloperUnit, GameRulesUnit;

Type
    PGameDataList = ^TGameDataList;

    TGameData = Record
        Color: TColors;
        Figure: TFigureType;
        Case IsAtField: Boolean Of
            True:
                (IsPromoted: Boolean; X, Y: Integer);
            False:
                (Count: Integer; Active: TColors);
    End;

    TGameDataList = Record
        Data: TGameData;
        Prev: PGameDataList;
        Next: PGameDataList;
    End;

    TFileType = File Of TGameData;

    TMainForm = Class(TForm)
        DGGameField: TDrawGrid;
        ImBLance: TImage;
        ImBKnight: TImage;
        ImBRook: TImage;
        ImBBishop: TImage;
        ImBSilver: TImage;
        ImBPawn: TImage;
        ImBGold: TImage;
        EdBPawnCount: TEdit;
        ImWSilver: TImage;
        ImWBishop: TImage;
        ImWRook: TImage;
        ImWKnight: TImage;
        ImWLance: TImage;
        ImWGold: TImage;
        ImWPawn: TImage;
        EdBKnightCount: TEdit;
        EdWSilverCount: TEdit;
        EdWBishopCount: TEdit;
        EdWRookCount: TEdit;
        EdWKnightCount: TEdit;
        EdWLanceCount: TEdit;
        EdWPawnCount: TEdit;
        EdBLanceCount: TEdit;
        EdWGoldCount: TEdit;
        EdBGoldCount: TEdit;
        EdBSilverCount: TEdit;
        EdBBishopCount: TEdit;
        EdBRookCount: TEdit;
        MainMenu1: TMainMenu;
        OpenFileMenu: TMenuItem;
        SaveFileMenu: TMenuItem;
        SaveGameToFile: TSaveDialog;
        OpenGameFile: TOpenDialog;
        AboutDeveloperMenu: TMenuItem;
        GameRulesMenu: TMenuItem;
        NewGameMenu: TMenuItem;
        Procedure DGGameFieldDrawCell(Sender: TObject; ACol, ARow: LongInt;
            Rect: TRect; State: TGridDrawState);
        Procedure DrawFigurePng(Rect: TRect; Canvas: TCanvas; Fg: TFigureType;
            Clr: TColors; IsProm: Boolean);
        Procedure SwapElements(ARow, ACol: Integer);
        Procedure FormCreate(Sender: TObject);
        Procedure ClickToCell(ARow, ACol: Integer);
        Procedure DGGameFieldSelectCell(Sender: TObject; ACol, ARow: LongInt;
            Var CanSelect: Boolean);
        Procedure MakePromotion(ACol, ARow: Integer);
        Procedure EatingFigure(Figure: TFigureType; Color: TColors);
        Procedure IncOutFigure(Edit: TEdit);
        Procedure DivOutFigure(Edit: TEdit);
        Function FormHelp(Command: Word; Data: THelpEventData;
            Var CallHelp: Boolean): Boolean;
        Procedure ImBPawnClick(Sender: TObject);
        Procedure DivFigureCount();
        Procedure ImBLanceClick(Sender: TObject);
        Procedure ImBKnightClick(Sender: TObject);
        Procedure ImBRookClick(Sender: TObject);
        Procedure ImBBishopClick(Sender: TObject);
        Procedure ImBSilverClick(Sender: TObject);
        Procedure ImBGoldClick(Sender: TObject);
        Procedure ImWPawnClick(Sender: TObject);
        Procedure ImWLanceClick(Sender: TObject);
        Procedure ImWKnightClick(Sender: TObject);
        Procedure ImWRookClick(Sender: TObject);
        Procedure ImWBishopClick(Sender: TObject);
        Procedure ImWSilverClick(Sender: TObject);
        Procedure ImWGoldClick(Sender: TObject);
        Procedure ShowEndForm();
        Procedure NewGameMenuClick(Sender: TObject);
        Procedure Initialize();
        Procedure SaveFromOutThereBlack(Var F: TFileType);
        Procedure SaveFromOutThereWhite(Var F: TFileType);
        Procedure ZeroizeOutsideCount();
        Procedure SaveFileMenuClick(Sender: TObject);
        Procedure OpenFileMenuClick(Sender: TObject);
        Procedure WriteCountFromFile(Var Head: PGameDataList);
        Procedure SaveFieldToFile(Var F: TFileType);
        Procedure AboutDeveloperClick(Sender: TObject);
        Procedure GameRulesMenuClick(Sender: TObject);

    Private
        { Private declarations }
    Public
        { Public declarations }
    End;

Var
    MainForm: TMainForm;

Implementation

Const
    OUTSIDE_FIGURES_COUNT = 14;
    StartPos: Array [0 .. BOARD_SIZE - 1, 0 .. BOARD_SIZE - 1] Of TFigureType =
        ((FgLance, FgKnight, FgSilver, FgGold, FgKing, FgGold, FgSilver,
        FgKnight, FgLance), (FgNone, FgRook, FgNone, FgNone, FgNone, FgNone,
        FgNone, FgBishop, FgNone), (FgPawn, FgPawn, FgPawn, FgPawn, FgPawn,
        FgPawn, FgPawn, FgPawn, FgPawn), (FgNone, FgNone, FgNone, FgNone,
        FgNone, FgNone, FgNone, FgNone, FgNone), (FgNone, FgNone, FgNone,
        FgNone, FgNone, FgNone, FgNone, FgNone, FgNone),
        (FgNone, FgNone, FgNone, FgNone, FgNone, FgNone, FgNone, FgNone,
        FgNone), (FgPawn, FgPawn, FgPawn, FgPawn, FgPawn, FgPawn, FgPawn,
        FgPawn, FgPawn), (FgNone, FgBishop, FgNone, FgNone, FgNone, FgNone,
        FgNone, FgRook, FgNone), (FgLance, FgKnight, FgSilver, FgGold, FgKing,
        FgGold, FgSilver, FgKnight, FgLance));

Var
    IsInputFromOut: Boolean = False;
    ActiveFigureFromOut: TFigureType = FgNone;
    ActiveUser: TColors;
    Field: TBoardMatrix;
    ActiveRow, ActiveCol: Integer;
    GameStatus: TGameStatus;

{$R *.dfm}

Procedure TMainForm.ZeroizeOutsideCount();
Begin
    EdBPawnCount.Text := '0';
    EdBLanceCount.Text := '0';
    EdBKnightCount.Text := '0';
    EdBRookCount.Text := '0';
    EdBBishopCount.Text := '0';
    EdBSilverCount.Text := '0';
    EdBGoldCount.Text := '0';

    EdWPawnCount.Text := '0';
    EdWLanceCount.Text := '0';
    EdWKnightCount.Text := '0';
    EdWRookCount.Text := '0';
    EdWBishopCount.Text := '0';
    EdWSilverCount.Text := '0';
    EdWGoldCount.Text := '0';
End;

Procedure DeleteList(Var Head: PGameDataList);
Var
    Curr, Prev: PGameDataList;
Begin
    Curr := Head;
    Head := Nil;
    While Curr <> Nil Do
    Begin
        Prev := Curr;
        Curr := Prev.Next;
        Dispose(Prev);
    End;
End;

Procedure TMainForm.SaveFromOutThereWhite(Var F: TFileType);
Var
    Data: TGameData;
Begin
    With Data Do
    Begin
        Color := CWhite;
        IsAtField := False;
        Active := ActiveUser;

        Figure := FgPawn;
        Count := StrToint(EdWPawnCount.Text);
    End;
    Write(F, Data);

    Data.Figure := FgLance;
    Data.Count := StrToint(EdWLanceCount.Text);
    Write(F, Data);

    Data.Figure := FgKnight;
    Data.Count := StrToint(EdWKnightCount.Text);
    Write(F, Data);

    Data.Figure := FgRook;
    Data.Count := StrToint(EdWRookCount.Text);
    Write(F, Data);

    Data.Figure := FgBishop;
    Data.Count := StrToint(EdWBishopCount.Text);
    Write(F, Data);

    Data.Figure := FgSilver;
    Data.Count := StrToint(EdWSilverCount.Text);
    Write(F, Data);

    Data.Figure := FgGold;
    Data.Count := StrToint(EdWGoldCount.Text);
    Write(F, Data);
End;

Procedure TMainForm.SaveFromOutThereBlack(Var F: TFileType);
Var
    Data: TGameData;
Begin
    With Data Do
    Begin
        Color := CBlack;
        IsAtField := False;
        Active := ActiveUser;

        Figure := FgPawn;
        Count := StrToint(EdBPawnCount.Text);
    End;
    Write(F, Data);

    Data.Figure := FgLance;
    Data.Count := StrToint(EdBLanceCount.Text);
    Write(F, Data);

    Data.Figure := FgKnight;
    Data.Count := StrToint(EdBKnightCount.Text);
    Write(F, Data);

    Data.Figure := FgRook;
    Data.Count := StrToint(EdBRookCount.Text);
    Write(F, Data);

    Data.Figure := FgBishop;
    Data.Count := StrToint(EdBBishopCount.Text);
    Write(F, Data);

    Data.Figure := FgSilver;
    Data.Count := StrToint(EdBSilverCount.Text);
    Write(F, Data);

    Data.Figure := FgGold;
    Data.Count := StrToint(EdBGoldCount.Text);
    Write(F, Data);
End;

Procedure TMainForm.SaveFieldToFile(Var F: TFileType);
Var
    Data: TGameData;
    I, J: Integer;
Begin
    Data.IsAtField := True;
    For I := 0 To High(Field) Do
        For J := 0 To High(Field[I]) Do
        Begin
            If Field[I, J].Color = CBlack Then
                Data.Color := CBlack
            Else
                Data.Color := CWhite;
            If Field[I, J].IsFigure Then
            Begin
                Data.Figure := Field[I, J].Figure;
                Data.IsPromoted := Field[I, J].IsPromoted;
            End
            Else
            Begin
                Data.Figure := FgNone;
                Data.IsPromoted := False;
            End;
            Data.X := I;
            Data.Y := J;
            Write(F, Data);
        End;
End;

Function CheckWriteable(Var F: TFileType): Boolean;
Begin
    Try
        Rewrite(F);
        Result := True;
        CloseFile(F);
    Except
        Result := False;
    End;
End;

Procedure TMainForm.SaveFileMenuClick(Sender: TObject);
Var
    FileName: String;
    OutputFile: TFileType;
Begin
    If SaveGameToFile.Execute Then
    Begin
        FileName := SaveGameToFile.FileName;
        If ExtractFileExt(FileName) <> '.shogi' Then
            FileName := FileName + '.shogi';
        AssignFile(OutputFile, FileName);
        If CheckWriteable(OutputFile) Then
        Begin
            Rewrite(OutputFile);
            Seek(OutputFile, 0);

            SaveFieldToFile(OutputFile);
            SaveFromOutThereBlack(OutputFile);
            SaveFromOutThereWhite(OutputFile);
            SaveFileMenu.Enabled := False;
            CloseFile(OutputFile);
        End
        Else
            Application.MessageBox('Невозможно записать данные в файл!',
                'Ошибка!', MB_OK Or MB_ICONERROR);
    End;
End;

Function CheckReadable(Var F: TFileType): Boolean;
Begin
    Try
        Reset(F);
        Result := True;
        CloseFile(F);
    Except
        Result := False;
    End;
End;

Procedure TMainForm.WriteCountFromFile(Var Head: PGameDataList);
Var
    Curr: PGameDataList;
    I, ARow, ACol: Integer;
Begin
    Curr := Head;
    For I := 0 To BOARD_SIZE * BOARD_SIZE - 1 DO
    Begin
        ARow := Curr.Data.X;
        ACol := Curr.Data.Y;
        With Field[ARow, ACol] Do
        Begin
            If Curr.Data.Figure <> FgNone Then
            Begin
                IsFigure := True;
                Figure := Curr.Data.Figure;
                Color := Curr.Data.Color;
                IsPromoted := Curr.Data.IsPromoted;
            End
            Else
                IsFigure := False;
        End;
        Curr := Curr.Next;
    End;

    ActiveUser := Curr.Data.Active;

    For I := 0 To OUTSIDE_FIGURES_COUNT - 1 Do
    Begin
        Case Curr.Data.Color Of
            CBlack:
                Case Curr.Data.Figure Of
                    FgPawn:
                        EdBPawnCount.Text := IntToStr(Curr.Data.Count);
                    FgLance:
                        EdBLanceCount.Text := IntToStr(Curr.Data.Count);
                    FgKnight:
                        EdBKnightCount.Text := IntToStr(Curr.Data.Count);
                    FgRook:
                        EdBRookCount.Text := IntToStr(Curr.Data.Count);
                    FgBishop:
                        EdBBishopCount.Text := IntToStr(Curr.Data.Count);
                    FgSilver:
                        EdBSilverCount.Text := IntToStr(Curr.Data.Count);
                    FgGold:
                        EdBGoldCount.Text := IntToStr(Curr.Data.Count);
                End;
            CWhite:
                Case Curr.Data.Figure Of
                    FgPawn:
                        EdWPawnCount.Text := IntToStr(Curr.Data.Count);
                    FgLance:
                        EdWLanceCount.Text := IntToStr(Curr.Data.Count);
                    FgKnight:
                        EdWKnightCount.Text := IntToStr(Curr.Data.Count);
                    FgRook:
                        EdWRookCount.Text := IntToStr(Curr.Data.Count);
                    FgBishop:
                        EdWBishopCount.Text := IntToStr(Curr.Data.Count);
                    FgSilver:
                        EdWSilverCount.Text := IntToStr(Curr.Data.Count);
                    FgGold:
                        EdWGoldCount.Text := IntToStr(Curr.Data.Count);
                End;
        End;
        Curr := Curr.Next;
    End;
End;

Procedure TMainForm.OpenFileMenuClick(Sender: TObject);
Var
    InputFile: TFileType;
    FileName: String;
    Data: TGameData;
    DataList, Head, Tail: PGameDataList;
    DataIsCorrect: Boolean;
    I: Integer;
Begin
    Head := Nil;
    Tail := Nil;
    If OpenGameFile.Execute Then
    Begin
        FileName := OpenGameFile.FileName;
        If ExtractFileExt(FileName) = '.shogi' Then
        Begin
            AssignFile(InputFile, FileName);
            If CheckReadable(InputFile) Then
            Begin
                Reset(InputFile);
                I := 0;
                DataIsCorrect := True;
                Seek(InputFile, 0);
                Try
                    Read(InputFile, Data);
                    New(DataList);
                    DataList.Data := Data;
                    DataList.Prev := Nil;
                    DataList.Next := Nil;
                    Head := DataList;
                    Tail := DataList;
                    Inc(I);

                Except
                    DataIsCorrect := False;
                    Application.MessageBox('Данные в файле некорректны!',
                        'Ошибка!', MB_OK Or MB_ICONERROR);
                End;

                While DataIsCorrect And
                    (I < Sqr(BOARD_SIZE) + OUTSIDE_FIGURES_COUNT) Do
                Begin
                    Try
                        Read(InputFile, Data);
                        New(DataList);
                        DataList.Data := Data;
                        Tail.Next := DataList;
                        DataList.Prev := Tail;
                        Tail := DataList;
                    Except
                        DataIsCorrect := False;
                        Application.MessageBox('Данные в файле некорректны!',
                            'Ошибка!', MB_OK Or MB_ICONERROR)
                    End;
                    Inc(I);
                End;

                If DataIsCorrect And EOF(InputFile) Then
                Begin
                    ClearCells(Field);
                    WriteCountFromFile(Head);
                    CheckGameStatus(Field, ActiveUser, GameStatus);
                    DGGameField.Invalidate;
                End
                Else
                    Application.MessageBox('Данные в файле некорректны!',
                        'Ошибка!', MB_OK Or MB_ICONERROR);
                CloseFile(InputFile);
                DeleteList(Head);
            End
            Else
                Application.MessageBox('Файл закрыт для чтения!', 'Ошибка!',
                    MB_OK Or MB_ICONERROR)
        End
        Else
            Application.MessageBox('Неверное расширение файла!', 'Ошибка!',
                MB_OK Or MB_ICONERROR)
    End;

End;

Procedure TMainForm.ShowEndForm();
Var
    NewForm: TGameEndForm;
Begin
    NewForm := TGameEndForm.Create(Self);
    Try
        NewForm.ChangeResCaption(ActiveUser);
        NewForm.ShowModal;
    Finally
        NewForm.Free;
    End;
End;

Procedure SwapActiveUser;
Begin
    ActiveUser := NextColor(ActiveUser);
End;

Procedure TMainForm.Initialize();
Var
    I, J: Integer;
Begin
    SetLength(Field, BOARD_SIZE, BOARD_SIZE);
    For I := 0 To High(Field) Do
        For J := 0 To High(Field[I]) Do
            With Field[I, J] Do
            Begin
                IsAvailable := False;

                If StartPos[I, J] = FgNone Then
                    IsFigure := False
                Else
                Begin
                    IsFigure := True;
                    Figure := StartPos[I, J];
                    IsPromoted := False;
                    If I > 4 Then
                        Color := CBlack
                    Else
                        Color := CWhite;
                End;
            End;

    ZeroizeOutsideCount();
    GameStatus := GNone;
    ActiveUser := CBlack;
    SaveFileMenu.Enabled := False;
    NewGameMenu.Enabled := False;

    DGGameField.Invalidate;
End;

Procedure TMainForm.DivFigureCount();
Begin
    Case ActiveUser Of
        CBlack:
            Case ActiveFigureFromOut Of
                FgPawn:
                    DivOutFigure(EdBPawnCount);
                FgLance:
                    DivOutFigure(EdBLanceCount);
                FgKnight:
                    DivOutFigure(EdBKnightCount);
                FgSilver:
                    DivOutFigure(EdBSilverCount);
                FgRook:
                    DivOutFigure(EdBRookCount);
                FgBishop:
                    DivOutFigure(EdBBishopCount);
                FgGold:
                    DivOutFigure(EdBGoldCount);
            End;
        CWhite:
            Case ActiveFigureFromOut Of
                FgPawn:
                    DivOutFigure(EdWPawnCount);
                FgLance:
                    DivOutFigure(EdWLanceCount);
                FgKnight:
                    DivOutFigure(EdWKnightCount);
                FgSilver:
                    DivOutFigure(EdWSilverCount);
                FgRook:
                    DivOutFigure(EdWRookCount);
                FgBishop:
                    DivOutFigure(EdWBishopCount);
                FgGold:
                    DivOutFigure(EdWGoldCount);
            End;
    End;
End;

Procedure TMainForm.ImBBishopClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBBishopCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgBishop, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgBishop;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBGoldClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBGoldCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgGold, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgGold;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBKnightClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBKnightCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgKnight, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgKnight;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBLanceClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBLanceCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgLance, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgLance;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBPawnClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBPAwnCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgPawn, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgPawn;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBRookClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBRookCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgRook, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgRook;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImBSilverClick(Sender: TObject);
Begin
    If (ActiveUser = CBlack) And (StrToInt(EdBSilverCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgSilver, CBlack);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgSilver;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWBishopClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBBishopCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgBishop, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgBishop;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWGoldClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBGoldCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgGold, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgGold;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWKnightClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBKnightCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgKnight, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgKnight;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWLanceClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBLanceCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgLance, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgLance;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWPawnClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdWPAwnCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgPawn, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgPawn;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWRookClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBRookCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgRook, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgRook;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.ImWSilverClick(Sender: TObject);
Begin
    If (ActiveUser = CWhite) And (StrToInt(EdBSilverCount.Text) > 0) Then
    Begin
        InputFromOutThere(Field, FgSilver, CWhite);
        IsInputFromOut := True;
        ActiveFigureFromOut := FgSilver;
        DGGameField.Invalidate;
    End;
End;

Procedure TMainForm.DivOutFigure(Edit: TEdit);
Begin
    Edit.Text := IntToStr(StrToInt(Edit.Text) - 1)
End;

Procedure TMainForm.IncOutFigure(Edit: TEdit);
Begin
    Edit.Text := IntToStr(StrToInt(Edit.Text) + 1);
End;

Procedure TMainForm.EatingFigure(Figure: TFigureType; Color: TColors);
Begin
    Case Color Of
        CBlack:
            Case Figure Of
                FgPawn:
                    IncOutFigure(EdWPawnCount);
                FgLance:
                    IncOutFigure(EdWLanceCount);
                FgKnight:
                    IncOutFigure(EdWKnightCount);
                FgSilver:
                    IncOutFigure(EdWSilverCount);
                FgRook:
                    IncOutFigure(EdWRookCount);
                FgBishop:
                    IncOutFigure(EdWBishopCount);
                FgGold:
                    IncOutFigure(EdWGoldCount);
            End;
        CWhite:
            Case Figure Of
                FgPawn:
                    IncOutFigure(EdBPawnCount);
                FgLance:
                    IncOutFigure(EdBLanceCount);
                FgKnight:
                    IncOutFigure(EdBKnightCount);
                FgSilver:
                    IncOutFigure(EdBSilverCount);
                FgRook:
                    IncOutFigure(EdBRookCount);
                FgBishop:
                    IncOutFigure(EdBBishopCount);
                FgGold:
                    IncOutFigure(EdBGoldCount);
            End;
    End;
End;

Procedure TMainForm.MakePromotion(ACol, ARow: Integer);
// Реализует механику превращения фигур
Var
    MsgForm: TForm;
    BtnYesNo: TButton;
Begin
    With Field[ARow, ACol] Do
        If Not IsPromoted Then // Проверка возможности превращения
            If (Figure <> FgKing) And (Figure <> FgGold) Then
                If Color = CBlack Then
                Begin
                    // Рассматривается вариант когда фигура принадлежит чёрным
                    If (ARow < 3) Or (ActiveRow < 3) Then
                        // Находится или выходит фигура из лагеря белых
                        If ((ARow = Low(Field)) And
                            ((Figure = FgPawn) Or (Figure = FgLance) Or
                            (Figure = FgKnight))) Then
                            IsPromoted := True
                            // Если после хода фигура не будет иметь больше возможных ходов, то она превращается принудительно
                        Else
                        Begin // Создаем окно с запросом на превращение фигуры
                            MsgForm :=
                                CreateMessageDialog('Хотите превратить фигуру?',
                                MtConfirmation, [MbYes, MbNo]);
                            Try
                                // Предоставление возможности превратить фигуру
                                MsgForm.Caption := 'Превращение';
                                BtnYesNo :=
                                    TButton(MsgForm.FindComponent('Yes'));
                                If Assigned(BtnYesNo) Then
                                    BtnYesNo.Caption := 'Да';
                                // Изменение языка надписей на кнопках на русский

                                BtnYesNo :=
                                    TButton(MsgForm.FindComponent('No'));
                                If Assigned(BtnYesNo) Then
                                    BtnYesNo.Caption := 'Нет';
                                IsPromoted := (MsgForm.ShowModal = MrYes);
                                // Признак превращения устанавливается согласно решению игрока
                            Finally
                                MsgForm.Free;
                                // Освобождаем память выделенную под окно
                            End;
                        End
                End
                Else
                Begin
                    // Выполняются аналогичные действия если фигура принадлежит белым
                    If (ARow > 5) Or (ActiveRow > 5) Then
                        If ((ARow = High(Field)) And
                            ((Figure = FgPawn) Or (Figure = FgLance) Or
                            (Figure = FgKnight))) Then
                            IsPromoted := True
                        Else
                        Begin
                            MsgForm :=
                                CreateMessageDialog('Хотите превратить фигуру?',
                                MtConfirmation, [MbYes, MbNo]);
                            Try
                                MsgForm.Caption := 'Превращение';
                                BtnYesNo :=
                                    TButton(MsgForm.FindComponent('Yes'));
                                If Assigned(BtnYesNo) Then
                                    BtnYesNo.Caption := 'Да';

                                BtnYesNo :=
                                    TButton(MsgForm.FindComponent('No'));
                                If Assigned(BtnYesNo) Then
                                    BtnYesNo.Caption := 'Нет';
                                IsPromoted := (MsgForm.ShowModal = MrYes);
                            Finally
                                MsgForm.Free;
                            End;
                        End;
                End;
End;

Procedure TMainForm.NewGameMenuClick(Sender: TObject);
Begin
    Initialize();
End;

Procedure TMainForm.DrawFigurePng(Rect: TRect; Canvas: TCanvas; Fg: TFigureType;
    Clr: TColors; IsProm: Boolean);
Var
    Path: String;
    Im: TPNGImage;
Begin
    Im := TPNGImage.Create;
    Path := ExtractFilePath(Application.ExeName) + 'figures\';
    If Clr = CWhite Then
        Path := Path + 'W'
    Else
        Path := Path + 'B';
    If IsProm Then
        Path := Path + 'P';
    Case Fg Of
        FgPawn:
            Path := Path + 'Pawn';
        FgLance:
            Path := Path + 'Lance';
        FgKnight:
            Path := Path + 'Knight';
        FgSilver:
            Path := Path + 'Silver';
        FgGold:
            Path := Path + 'Gold';
        FgBishop:
            Path := Path + 'Bishop';
        FgRook:
            Path := Path + 'Rook';
        FgKing:
            Path := Path + 'King';
    End;
    Path := Path + '.png';

    Im.LoadFromFile(Path);

    Canvas.StretchDraw(Rect, Im);

    Im.Free;
End;

Procedure TMainForm.DGGameFieldDrawCell(Sender: TObject; ACol, ARow: LongInt;
    Rect: TRect; State: TGridDrawState);
Var
    Grid: TDrawGrid;
    DestRect: TRect;
    Num: Integer;
Begin
    Grid := Sender As TDrawGrid;
    Grid.Canvas.Brush.Color := RGB(130, 60, 0);
    Grid.Canvas.FillRect(Rect);

    With Field[ARow, ACol] Do
        If IsFigure Then
        Begin
            If IsAvailable Then
            Begin
                Grid.Canvas.Brush.Color := ClWebCornFlowerBlue;
                Grid.Canvas.FillRect(Rect);
            End;
            If (GameStatus = GCheck) And (Figure = FgKing) And
                (Color = ActiveUser) Then
            Begin
                Grid.Canvas.Brush.Color := ClRed;
                Grid.Canvas.FillRect(Rect);
            End;
            DrawFigurePng(Rect, Grid.Canvas, Figure, Color, IsPromoted);
        End
        Else If IsAvailable Then
        Begin
            Num := Round(Rect.Width * 0.6) Div 2;
            Grid.Canvas.Brush.Color := ClLime;
            Grid.Canvas.Ellipse(Rect.Left + Num, Rect.Top + Num,
                Rect.Left + Rect.Width - Num, Rect.Top + Rect.Width - Num);
        End;
End;

Procedure TMainForm.DGGameFieldSelectCell(Sender: TObject; ACol, ARow: LongInt;
    Var CanSelect: Boolean);
Begin
    ClickToCell(ARow, ACol);
End;

Procedure TMainForm.SwapElements(ARow, ACol: Integer);
Begin
    With Field[ARow, ACol] Do
    Begin
        If IsFigure Then
            EatingFigure(Figure, Color);

        IsFigure := True;
        Color := Field[ActiveRow][ActiveCol].Color;
        IsPromoted := Field[ActiveRow][ActiveCol].IsPromoted;
        Figure := Field[ActiveRow][ActiveCol].Figure;
    End;

    Field[ActiveRow, ActiveCol].IsFigure := False;
    ClearCells(Field);
End;

Procedure TMainForm.AboutDeveloperClick(Sender: TObject);
Var
    NewForm: TAboutDeveloperForm;
Begin
    NewForm := TAboutDeveloperForm.Create(Self);
    Try
        NewForm.ShowModal;
    Finally
        NewForm.Free;
    End;
End;

Procedure TMainForm.ClickToCell(ARow, ACol: Integer);
Begin
    If Field[ARow, ACol].IsAvailable Then
    Begin
        If Not IsInputFromOut Then
        Begin
            SwapElements(ARow, ACol);
            ClearCells(Field);
            DGGameField.Invalidate;
            MakePromotion(ACol, ARow);
        End
        Else
        Begin
            With Field[ARow, ACol] Do
            Begin
                IsFigure := True;
                Figure := ActiveFigureFromOut;
                Color := ActiveUser;
                IsPromoted := False;
            End;
            DivFigureCount();
            ClearCells(Field);
        End;

        SaveFileMenu.Enabled := True;
        NewGameMenu.Enabled := True;
        SwapActiveUser();

        CheckGameStatus(Field, ActiveUser, GameStatus);
        If GameStatus = GMate Then
            ShowEndForm();
    End
    Else If (Field[ARow, ACol].IsFigure) And
        (Field[ARow, ACol].Color = ActiveUser) Then
    Begin
        IsInputFromOut := False;
        ClearCells(Field);
        ActiveCol := ACol;
        ActiveRow := ARow;

        CheckWays(Field, ARow, ACol);

        DeleteBadPoints(Field, ARow, ACol, GameStatus);
    End
    Else
        ClearCells(Field);
    DGGameField.Invalidate;
End;

Procedure TMainForm.FormCreate(Sender: TObject);
Begin
    Initialize();
End;

Function TMainForm.FormHelp(Command: Word; Data: THelpEventData;
    Var CallHelp: Boolean): Boolean;
Begin
    CallHelp := False;
End;

Procedure TMainForm.GameRulesMenuClick(Sender: TObject);
Var
    NewForm: TGameRulesForm;
Begin
    NewForm := TGameRulesForm.Create(Self);
    Try
        NewForm.ShowModal;
    Finally
        NewForm.Free;
    End;
End;

End.
