VERSION 5.00
Begin VB.Form Form1 
   Caption         =   "Form1"
   ClientHeight    =   5230
   ClientLeft      =   40
   ClientTop       =   380
   ClientWidth     =   8020
   LinkTopic       =   "Form1"
   ScaleHeight     =   5230
   ScaleWidth      =   8020
   StartUpPosition =   3  '窗口缺省
   Begin VB.CommandButton Command3 
      Caption         =   "Command3"
      Height          =   970
      Left            =   2160
      Style           =   1  'Graphical
      TabIndex        =   2
      Top             =   3600
      Width           =   3250
   End
   Begin VB.CommandButton Command2 
      Caption         =   "Command1"
      Height          =   970
      Left            =   2160
      Style           =   1  'Graphical
      TabIndex        =   1
      Top             =   2400
      Width           =   3250
   End
   Begin VB.CommandButton Command1 
      Caption         =   "Command1"
      BeginProperty Font 
         Name            =   "微软雅黑"
         Size            =   14
         Charset         =   134
         Weight          =   400
         Underline       =   0   'False
         Italic          =   0   'False
         Strikethrough   =   0   'False
      EndProperty
      Height          =   970
      Left            =   2040
      Style           =   1  'Graphical
      TabIndex        =   0
      Top             =   600
      Width           =   3250
   End
End
Attribute VB_Name = "Form1"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Option Explicit

Private Sub Command3_Click()

' 通过Enabled属性的控制，来显示重画控件在Unenabled状态时的效果
If Command1.Enabled Then

Command1.Enabled = False

Else

Command1.Enabled = True

End If

End Sub

Private Sub Form_Load()
 
Me.Picture = LoadPicture("img.jpg")
CreateBGBrush Command1
CreateBGBrush Command2
CreateBGBrush Command3

' 安装子类化入口
Call Init(Me.hwnd)
Command1.Refresh
Command2.Refresh
Command3.Refresh
End Sub

Private Sub Form_Unload(Cancel As Integer)

' 卸载子类化
Call Terminate(Me.hwnd)

End Sub
