object AboutDeveloperForm: TAboutDeveloperForm
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  Caption = #1057#1105#1075#1080
  ClientHeight = 129
  ClientWidth = 454
  Color = clBtnFace
  Constraints.MaxHeight = 168
  Constraints.MaxWidth = 470
  Constraints.MinHeight = 168
  Constraints.MinWidth = 470
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  Scaled = False
  OnHelp = FormHelp
  TextHeight = 15
  object LbDeveloper: TLabel
    Left = 5
    Top = 1
    Width = 441
    Height = 89
    AutoSize = False
    Caption = 
      #1056#1072#1079#1088#1072#1073#1086#1090#1095#1080#1082': '#1041#1086#1088#1094#1077#1074#1080#1095' '#1057#1090#1072#1085#1080#1089#1083#1072#1074' '#1054#1083#1077#1075#1086#1074#1080#1095#13#10#13#10#1055#1086#1095#1090#1072': stasbortcevic' +
      'h@gmail.com'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object BtnClose: TButton
    Left = 200
    Top = 96
    Width = 70
    Height = 25
    Caption = #1047#1072#1082#1088#1099#1090#1100
    TabOrder = 0
    OnClick = BtnCloseClick
  end
end
