Unit MovesUnit;

Interface

Const
    BOARD_SIZE = 9;

Type
    TGameStatus = (GNone, GCheck, GMate);
    TFigureType = (FgNone, FgPawn, FgLance, FgKnight, FgSilver, FgGold,
        FgBishop, FgRook, FgKing);
    TColors = (CWhite, CBlack);

    TCell = Record
        IsAvailable: Boolean;
        Case IsFigure: Boolean Of
            True:
                (Figure: TFigureType; Color: TColors; IsPromoted: Boolean;)
    End;

    TBoardMatrix = Array Of Array Of TCell;

Procedure ClearCells(Var Board: TBoardMatrix);
Procedure CheckWays(Var Board: TBoardMatrix; ARow, ACol: Integer);
Procedure CheckGameStatus(Var Board: TBoardMatrix; CurrentColor: TColors;
    Var GameStatus: TGameStatus);
Procedure CheckAllTurns(Var Board: TBoardMatrix; Color: TColors);
Function NextColor(Color: TColors): TColors;
Procedure DeleteBadPoints(Const Board: TBoardMatrix; ARow, ACol: Integer;
    GameStatus: TGameStatus);
Procedure InputFromOutThere(Var Board: TBoardMatrix; Figure: TFigureType;
    Color: TColors);

Implementation

Uses
    SysUtils;

Procedure FillCells(Var Board: TBoardMatrix);
Var
    I, J: Integer;
Begin
    For I := 0 To High(Board) Do
        For J := 0 To High(Board[I]) Do
            If Not Board[I, J].IsFigure Then
                Board[I, J].IsAvailable := True;
End;

Procedure CopyMatrix(Var Dest: TBoardMatrix; Const Src: TBoardMatrix);
Var
    I, J: Integer;
Begin
    SetLength(Dest, 9, 9);

    For I := Low(Src) To High(Src) Do
        For J := Low(Src[I]) To High(Src[I]) Do
            Dest[I][J] := Src[I][J];
End;

Procedure ClearCells(Var Board: TBoardMatrix);
Var
    I, J: Integer;
Begin
    For I := 0 To BOARD_SIZE - 1 Do
        For J := 0 To BOARD_SIZE - 1 Do
            Board[I, J].IsAvailable := False;
End;

Function Checking(N: Integer; Const Board: TBoardMatrix): Boolean;
Begin
    Checking := (Not(N < Low(Board)) And Not(N > High(Board)));
End;

Function CheckFigureColor(Const Board: TBoardMatrix;
    Const X1, Y1, X2, Y2: Integer): Boolean;
Begin
    If Board[X1, Y1].IsFigure Then
        CheckFigureColor := (Board[X1, Y1].Color <> Board[X2, Y2].Color)
    Else
        CheckFigureColor := True;
End;

Function CheckingAvailable(Var Board: TBoardMatrix;
    X, Y, Dx, Dy: Integer): Boolean;
Var
    Check: Boolean;
    S: String;
Begin
    CheckingAvailable := False;
    If (Checking(X + Dx, Board)) And (Checking(Y + Dy, Board)) And
        (CheckFigureColor(Board, X + Dx, Y + Dy, X, Y)) Then
    Begin
        CheckingAvailable := Not Board[X + Dx, Y + Dy].IsFigure;
        Board[X + Dx, Y + Dy].IsAvailable := True;
    End;
End;

Procedure LineChecking(Var Board: TBoardMatrix; X, Y, X2, Y2: Integer);
Var
    Dx, Dy: Integer;
    Current: Boolean;
Begin
    Dx := X2;
    Dy := Y2;
    Current := True;

    While (Current) And (Checking(X + Dx, Board)) And
        (Checking(Y + Dy, Board)) Do
    Begin
        Current := CheckingAvailable(Board, X, Y, Dx, Dy);
        Inc(Dx, X2);
        Inc(Dy, Y2);
    End;
End;

Procedure CheckGoldMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Var
    Dir: Integer;
Begin
    CheckingAvailable(Board, ARow, ACol, -1, 0);
    CheckingAvailable(Board, ARow, ACol, 1, 0);
    CheckingAvailable(Board, ARow, ACol, 0, -1);
    CheckingAvailable(Board, ARow, ACol, 0, 1);

    If Board[ARow, ACol].Color = CBlack Then
        Dir := -1
    Else
        Dir := 1;
    CheckingAvailable(Board, ARow, ACol, Dir, 1);
    CheckingAvailable(Board, ARow, ACol, Dir, -1);
End;

Procedure CheckPawnMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Var
    Dir: Integer;
Begin
    If Board[ARow, ACol].IsPromoted Then
        CheckGoldMove(Board, ACol, ARow)
    Else
    Begin
        If Board[ARow, ACol].Color = CBlack Then
            Dir := -1
        Else
            Dir := 1;
        CheckingAvailable(Board, ARow, ACol, Dir, 0);
    End;
End;

Procedure CheckRookMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Begin
    LineChecking(Board, ARow, ACol, 1, 0);
    LineChecking(Board, ARow, ACol, -1, 0);
    LineChecking(Board, ARow, ACol, 0, 1);
    LineChecking(Board, ARow, ACol, 0, -1);
    If Board[ARow, ACol].IsPromoted Then
    Begin
        CheckingAvailable(Board, ARow, ACol, 1, 1);
        CheckingAvailable(Board, ARow, ACol, 1, -1);
        CheckingAvailable(Board, ARow, ACol, -1, 1);
        CheckingAvailable(Board, ARow, ACol, -1, -1);
    End;
End;

Procedure CheckKnightMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Var
    Dir: Integer;
Begin

    If Board[ARow, ACol].IsPromoted Then
        CheckGoldMove(Board, ACol, ARow)
    Else
    Begin
        If Board[ARow, ACol].Color = CBlack Then
            Dir := -1
        Else
            Dir := 1;

        CheckingAvailable(Board, ARow, ACol, 2 * Dir, 1);
        CheckingAvailable(Board, ARow, ACol, 2 * Dir, -1);
    End;
End;

Procedure CheckLanceMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Var
    Dir: Integer;
Begin
    If Board[ARow, ACol].IsPromoted Then
        CheckGoldMove(Board, ACol, ARow)
    Else
    Begin
        If Board[ARow, ACol].Color = CBlack Then
            Dir := -1
        Else
            Dir := 1;
        LineChecking(Board, ARow, ACol, Dir, 0);
    End;

End;

Procedure CheckBishopMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Begin
    LineChecking(Board, ARow, ACol, 1, 1);
    LineChecking(Board, ARow, ACol, 1, -1);
    LineChecking(Board, ARow, ACol, -1, 1);
    LineChecking(Board, ARow, ACol, -1, -1);
    If Board[ARow, ACol].IsPromoted Then
    Begin
        CheckingAvailable(Board, ARow, ACol, 1, 0);
        CheckingAvailable(Board, ARow, ACol, -1, 0);
        CheckingAvailable(Board, ARow, ACol, 0, 1);
        CheckingAvailable(Board, ARow, ACol, 0, -1);
    End;
End;

Procedure CheckSilverMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Var
    Dir: Integer;
Begin
    If Board[ARow, ACol].IsPromoted Then
        CheckGoldMove(Board, ACol, ARow)
    Else
    Begin
        CheckingAvailable(Board, ARow, ACol, 1, 1);
        CheckingAvailable(Board, ARow, ACol, 1, -1);
        CheckingAvailable(Board, ARow, ACol, -1, 1);
        CheckingAvailable(Board, ARow, ACol, -1, -1);

        If Board[ARow, ACol].Color = CBlack Then
            Dir := -1
        Else
            Dir := 1;
        CheckingAvailable(Board, ARow, ACol, Dir, 0);
    End;

End;

Procedure CheckKingMove(Var Board: TBoardMatrix; ACol, ARow: Integer);
Begin
    CheckingAvailable(Board, ARow, ACol, 0, 1);
    CheckingAvailable(Board, ARow, ACol, 0, -1);
    CheckingAvailable(Board, ARow, ACol, 1, 0);
    CheckingAvailable(Board, ARow, ACol, -1, 0);

    CheckingAvailable(Board, ARow, ACol, 1, 1);
    CheckingAvailable(Board, ARow, ACol, 1, -1);
    CheckingAvailable(Board, ARow, ACol, -1, 1);
    CheckingAvailable(Board, ARow, ACol, -1, -1);
End;

Procedure CheckAllFigures(Var Board: TBoardMatrix; CurrentColor: TColors);
Begin
    For Var I := Low(Board) To High(Board) Do
        For Var J := Low(Board) To High(Board) Do
            With Board[I][J] Do
                If (IsFigure) And (Color <> CurrentColor) Then
                    CheckWays(Board, I, J);
End;

Function IsKingUnderAttack(Const Board: TBoardMatrix;
    CurrentColor: TColors): Boolean;
Var
    NewBoard: TBoardMatrix;
Begin
    Result := True;
    CopyMatrix(Newboard, Board);
    ClearCells(NewBoard);

    CheckAllFigures(NewBoard, CurrentColor);

    For Var I := Low(Board) To High(Board) Do
        For Var J := Low(Board[I]) To High(Board[I]) Do
            With NewBoard[I][J] Do
                If (IsFigure) And (Figure = FgKing) And
                    (Color = CurrentColor) Then
                    Result := IsAvailable;
End;

Procedure SwapElement(Const Board: TBoardMatrix; X1, Y1, X2, Y2: Integer);
Begin
    With Board[X2, Y2] Do
    Begin
        IsFigure := True;
        Figure := Board[X1, Y1].Figure;
        IsPromoted := Board[X1, Y1].IsPromoted;
        Color := Board[X1, Y1].Color;
    End;
    Board[X1, Y1].IsFigure := False;
End;

Procedure CheckGameStatus(Var Board: TBoardMatrix; CurrentColor: TColors;
    Var GameStatus: TGameStatus);
Var
    KingX, KingY: ShortInt;
    IsKingInCheck, HasAnyValidMove: Boolean;
    TempBoard, CheckTempBoard: TBoardMatrix;
    I, J, X, Y: Integer;
Begin
    ClearCells(Board);

    CheckAllFigures(Board, CurrentColor);
    For I := Low(Board) To High(Board) Do
        For J := Low(Board[I]) To High(Board[I]) Do
            With Board[I][J] Do
                If (IsFigure) And (Figure = FgKing) And
                    (Color = CurrentColor) Then
                Begin
                    KingX := I;
                    KingY := J;
                End;

    IsKingInCheck := Board[KingX][KingY].IsAvailable;

    ClearCells(Board);

    HasAnyValidMove := False;
    For I := Low(Board) To High(Board) Do
        For J := Low(Board[I]) To High(Board[I]) Do
            With Board[I][J] Do
                If (IsFigure) And (Color = CurrentColor) Then
                Begin
                    CopyMatrix(TempBoard, Board);
                    CheckWays(TempBoard, I, J);
                    For X := Low(TempBoard) To High(TempBoard) Do
                        For Y := Low(TempBoard[X]) To High(TempBoard[X]) Do
                            If TempBoard[X][Y].IsAvailable Then
                            Begin
                                CopyMatrix(CheckTempBoard, TempBoard);
                                ClearCells(CheckTempBoard);

                                SwapElement(CheckTempBoard, I, J, X, Y);
                                If Not IsKingUnderAttack(CheckTempBoard,
                                    CurrentColor) Then
                                    HasAnyValidMove := True;
                                SwapElement(CheckTempBoard, X, Y, I, J);
                            End;
                    If HasAnyValidMove Then
                        Break;
                End;

    If IsKingInCheck Then
    Begin
        If HasAnyValidMove Then
            GameStatus := GCheck
        Else
            GameStatus := GMate;
    End
    Else
    Begin
        If HasAnyValidMove Then
            GameStatus := GNone
    End;
End;

Procedure DeleteBadPoints(Const Board: TBoardMatrix; ARow, ACol: Integer;
    GameStatus: TGameStatus);
Var
    X, Y: Integer;
    NewBoard: TBoardMatrix;
Begin
    For X := Low(Board) To High(Board) Do
        For Y := Low(Board[X]) To High(Board[X]) Do
            If Board[X, Y].IsAvailable Then
            Begin
                CopyMatrix(NewBoard, Board);
                ClearCells(NewBoard);

                SwapElement(NewBoard, ARow, ACol, X, Y);
                Board[X, Y].IsAvailable := Not IsKingUnderAttack(NewBoard,
                    Board[ARow, ACol].Color);
            End;
End;

Procedure CheckAllTurns(Var Board: TBoardMatrix; Color: TColors);
Var
    I, J: Integer;
Begin
    For I := 0 To BOARD_SIZE - 1 Do
        For J := 0 To BOARD_SIZE - 1 Do
            If (Board[I, J].Color = Color) And (Board[I, J].IsFigure) Then
                CheckWays(Board, J, I);
End;

Function NextColor(Color: TColors): TColors;
Begin
    Result := TColors((Ord(Color) + 1) Mod 2);
End;

Procedure CheckWays(Var Board: TBoardMatrix; ARow, ACol: Integer);
Begin
    Case Board[ARow, ACol].Figure Of
        FgPawn:
            CheckPawnMove(Board, ACol, ARow);
        FgRook:
            CheckRookMove(Board, ACol, ARow);
        FgBishop:
            CheckBishopMove(Board, ACol, ARow);
        FgLance:
            CheckLanceMove(Board, ACol, ARow);
        FgKnight:
            CheckKnightMove(Board, ACol, ARow);
        FgSilver:
            CheckSilverMove(Board, ACol, ARow);
        FgGold:
            CheckGoldMove(Board, ACol, ARow);
        FgKing:
            CheckKingMove(Board, ACol, ARow);
    End;
End;

Procedure DeleteBadPawnInputPoints(Var Board: TBoardMatrix; Clr: TColors);
Var
    I, J, K, L, H: Integer;
Begin
    Case Clr Of
        CBlack:
            Begin
                L := Low(Board) + 1;
                H := High(Board);
                For I := Low(Board) To High(Board) Do
                    Board[Low(Board), I].IsAvailable := False;
            End;
        CWhite:
            Begin
                L := Low(Board);
                H := High(Board) - 1;
                For I := Low(Board) To High(Board) Do
                    Board[High(Board), I].IsAvailable := False;
            End;
    End;

    For I := 0 To High(Board) Do
        For J := L To H Do
            With Board[J, I] Do
                If (IsFigure) And (Figure = FgPawn) And Not IsPromoted And
                    (Clr = Color) Then
                    For K := Low(Board) To High(Board) Do
                        Board[K, I].IsAvailable := False;

End;

Procedure DeleteBadLanceInputPoints(Var Board: TBoardMatrix; Clr: TColors);
Var
    I: Integer;
Begin
    Case Clr Of
        CBlack:
            Begin
                For I := Low(Board) To High(Board) Do
                    Board[Low(Board), I].IsAvailable := False;
            End;
        CWhite:
            Begin
                For I := Low(Board) To High(Board) Do
                    Board[High(Board), I].IsAvailable := False;
            End;
    End;
End;

Procedure DeleteBadKnightInputPoints(Var Board: TBoardMatrix; Clr: TColors);
Var
    I, J: Integer;
Begin
    Case Clr Of
        CBlack:
            Begin
                For I := Low(Board) To High(Board) Do
                    For J := Low(Board) To Low(Board) + 1 Do
                        Board[J, I].IsAvailable := False;
            End;
        CWhite:
            Begin
                For I := Low(Board) To High(Board) Do
                    For J := High(Board) - 1 To High(Board) Do
                        Board[J, I].IsAvailable := False;
            End;
    End;
End;

Procedure InputFromOutThere(Var Board: TBoardMatrix; Figure: TFigureType;
    Color: TColors);
Begin
    ClearCells(Board);
    FillCells(Board);
    Case Figure Of
        FgPawn:
            DeleteBadPawnInputPoints(Board, Color);
        FgLance:
            DeleteBadLanceInputPoints(Board, Color);
        FgKnight:
            DeleteBadKnightInputPoints(Board, Color);
    End;
End;

End.
