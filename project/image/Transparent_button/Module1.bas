Attribute VB_Name = "Module1"
'④加入一个模块并录入代码
Option Explicit
Private Const NULL_BRUSH        As Long = 5
Private Declare Function GetStockObject Lib "gdi32" (ByVal nIndex As Long) As Long


'  -- 引用Win32Api –
' 得到默认的窗口消息处理过程的地址需要的API

Private Declare Function GetWindowLong Lib "user32" Alias "GetWindowLongA" (ByVal hwnd As Long, ByVal nIndex As Long) As Long

' 设置一个新的窗口消息处理过程的地址需要的API

Private Declare Function SetWindowLong Lib "user32" Alias "SetWindowLongA" (ByVal hwnd As Long, ByVal nIndex As Long, ByVal dwNewLong As Long) As Long

' 给指定的窗口消息处理过程传递消息需要的API

Private Declare Function CallWindowProc Lib "user32" Alias "CallWindowProcA" (ByVal lpPrevWndFunc As Long, ByVal hwnd As Long, ByVal Msg As Long, ByVal wParam As Long, ByVal lParam As Long) As Long

' 内存拷贝

Private Declare Sub CopyMemory Lib "kernel32" Alias "RtlMoveMemory" (Destination As Any, Source As Any, ByVal Length As Long)

Const GWL_WNDPROC = (-4&)

Dim PrevWndProc&

Private Const WM_DESTROY = &H2

Private Const WM_DRAWITEM = &H2B

Private Type RECT
  Left   As Long
 Top  As Long
  Right   As Long
 Bottom  As Long

End Type

' WM_DRAWITEM需要处理的结构体

Private Type DRAWITEMSTRUCT

CtlType  As Long

CtlID  As Long

itemID  As Long

itemAction  As Long

itemState  As Long

hwndItem  As Long

hDC  As Long

rcItem  As RECT

itemData  As Long

End Type

'  Owner draw 常量

Private Const ODT_BUTTON = 4

'  Owner draw 动作

Private Const ODA_DRAWENTIRE = &H1

Private Const ODA_SELECT = &H2

Private Const ODA_FOCUS = &H4

'  Owner draw 状态

Private Const ODS_SELECTED = &H1

Private Const ODS_GRAYED = &H2

Private Const ODS_DISABLED = &H4

Private Const ODS_CHECKED = &H8

Private Const ODS_FOCUS = &H10

' 得到指定窗口的文本

Private Declare Function GetWindowText Lib "user32" Alias "GetWindowTextA" (ByVal hwnd As Long, ByVal lpString As String, ByVal cch As Long) As Long

' GDI相关API函数，重画Button时使用

Private Declare Function SelectObject Lib "gdi32" (ByVal hDC As Long, ByVal hObject As Long) As Long

Private Declare Function CreateSolidBrush Lib "gdi32" (ByVal crColor As Long) As Long

Private Declare Function DeleteObject Lib "gdi32" (ByVal hObject As Long) As Long

Private Declare Function GetSysColor Lib "user32" (ByVal nIndex As Long) As Long

' 色彩常量

Const COLOR_SCROLLBAR = 0

Const COLOR_BACKGROUND = 1

Const COLOR_ACTIVECAPTION = 2

Const COLOR_INACTIVECAPTION = 3

Const COLOR_MENU = 4

Const COLOR_WINDOW = 5

Const COLOR_WINDOWFRAME = 6

Const COLOR_MENUTEXT = 7

Const COLOR_WINDOWTEXT = 8

Const COLOR_CAPTIONTEXT = 9

Const COLOR_ACTIVEBORDER = 10

Const COLOR_INACTIVEBORDER = 11

Const COLOR_APPWORKSPACE = 12

Const COLOR_HIGHLIGHT = 13

Const COLOR_HIGHLIGHTTEXT = 14

Const COLOR_BTNFACE = 15

Const COLOR_BTNSHADOW = 16

Const COLOR_GRAYTEXT = 17

Const COLOR_BTNTEXT = 18

Const COLOR_INACTIVECAPTIONTEXT = 19

Const COLOR_BTNHIGHLIGHT = 20

Private Declare Function FillRect Lib "user32" (ByVal hDC As Long, lpRect As RECT, ByVal hBrush As Long) As Long

Private Declare Function FrameRect Lib "user32" (ByVal hDC As Long, lpRect As RECT, ByVal hBrush As Long) As Long

Private Declare Function CreatePen Lib "gdi32" (ByVal nPenStyle As Long, ByVal nWidth As Long, ByVal crColor As Long) As Long

' 画笔格式

Const PS_SOLID = 0

Const PS_DASH = 1       '  -------

Const PS_DOT = 2       '  .......

Const PS_DASHDOT = 3       '  _._._._

Const PS_DASHDOTDOT = 4       '  _.._.._

Const PS_NULL = 5

Const PS_INSIDEFRAME = 6

Const PS_USERSTYLE = 7

Const PS_ALTERNATE = 8

Const PS_STYLE_MASK = &HF

Private Declare Function MoveToEx Lib "gdi32" (ByVal hDC As Long, ByVal x As Long, ByVal y As Long, lpPoint As POINTAPI) As Long

Private Declare Function LineTo Lib "gdi32" (ByVal hDC As Long, ByVal x As Long, ByVal y As Long) As Long

Private Type POINTAPI

 x  As Long
 
 y  As Long

End Type

Private Declare Function DrawText Lib "user32" Alias "DrawTextA" (ByVal hDC As Long, ByVal lpStr As String, ByVal nCount As Long, lpRect As RECT, ByVal wFormat As Long) As Long

Private Const DT_SINGLELINE = &H20

Private Const DT_CENTER = &H1

Private Const DT_VCENTER = &H4

Private Declare Function SetTextColor Lib "gdi32" (ByVal hDC As Long, ByVal crColor As Long) As Long

Private Declare Function SetBkMode Lib "gdi32" (ByVal hDC As Long, ByVal nBkMode As Long) As Long

Private Const TRANSPARENT = 1
Public Declare Function GetDC Lib "user32" (ByVal hwnd As Long) As Long
Public Declare Function CreateCompatibleDC Lib "gdi32" (ByVal hDC As Long) As Long
Public Declare Function CreateCompatibleBitmap Lib "gdi32" (ByVal hDC As Long, ByVal nWidth As Long, ByVal nHeight As Long) As Long
Public Declare Function CreatePatternBrush Lib "gdi32" (ByVal hBitmap As Long) As Long
Public Declare Function DeleteDC Lib "gdi32" (ByVal hDC As Long) As Long
Public Declare Function BitBlt Lib "gdi32" (ByVal hDestDC As Long, ByVal x As Long, ByVal y As Long, ByVal nWidth As Long, ByVal nHeight As Long, ByVal hSrcDC As Long, ByVal xSrc As Long, ByVal ySrc As Long, ByVal dwRop As Long) As Long
Public Declare Function ReleaseDC Lib "user32" (ByVal hwnd As Long, ByVal hDC As Long) As Long
Public Declare Function GetProp Lib "user32" Alias "GetPropA" (ByVal hwnd As Long, ByVal lpString As String) As Long
Public Declare Function RemoveProp Lib "user32" Alias "RemovePropA" (ByVal hwnd As Long, ByVal lpString As String) As Long
Public Declare Function SetProp Lib "user32" Alias "SetPropA" (ByVal hwnd As Long, ByVal lpString As String, ByVal hData As Long) As Long

Dim CustomBGBrush As Long
'  – 声明结束 --

Public Sub CreateBGBrush(aTxtBox As Control)

 Dim screenDC As Long ' The screen's device context.
 Dim imgLeft As Long ' The X location inside the image which we are going to copy from.
 Dim imgTop As Long ' The Y location inside the image which we are going to copy from.
 Dim picDC As Long ' A temporary DC to pull the form's picture into
 Dim picBmp As Long ' the 1x1 bitmap which is created with picDC
 Dim aTempBmp As Long ' A temporary bitmap we'll use to create the pattern brush for our textbox
 Dim aTempDC As Long ' the temporary device context used to hold aTempBmp
 Dim txtWid As Long ' The form's width
 Dim txtHgt As Long ' the form's height.
 Dim solidBrush As Long ' Solid brush used to color in the bitmap... incase the textbox
 ' gets sized outside the dimensions of the picture
 Dim aRect As RECT ' Rectangle to fill in with solid brush
 
 If aTxtBox.Parent.Picture Is Nothing Then Exit Sub
 ' Get our form's dimensions, in pixels
 txtWid = aTxtBox.Width / Screen.TwipsPerPixelX
 txtHgt = aTxtBox.Height / Screen.TwipsPerPixelY
 ' Get the location within the bitmap picture we're copying from
 imgLeft = aTxtBox.Left / Screen.TwipsPerPixelX
 imgTop = aTxtBox.Top / Screen.TwipsPerPixelY
 
 ' Get the screen's device context
 screenDC = GetDC(0)
 ' Create a device context to hold the form's picture.
 picDC = CreateCompatibleDC(screenDC)
 picBmp = SelectObject(picDC, aTxtBox.Parent.Picture.Handle)
 ' Create a temporary bitmap to blt the underlying image onto
 aTempDC = CreateCompatibleDC(screenDC)
 aTempBmp = CreateCompatibleBitmap(screenDC, txtWid, txtHgt)
 
 DeleteObject SelectObject(aTempDC, aTempBmp)
 ' create a brush the color of BUTTON_FACE
 solidBrush = CreateSolidBrush(GetSysColor(15))
 aRect.Right = txtWid
 aRect.Bottom = txtHgt
 ' Fill in the area
 FillRect aTempDC, aRect, solidBrush
 ' clean up our resource
 DeleteObject solidBrush
 ' Transfer the image
 BitBlt aTempDC, 0, 0, txtWid, txtHgt, picDC, imgLeft, imgTop, vbSrcCopy
 ' Check to make sure that a brush hasn't already been made for this one
 If GetProp(aTxtBox.hwnd, "CustomBGBrush") <> 0 Then
 ' If so, then delete it and free its memory before storing the new one's handle.
 DeleteObject GetProp(aTxtBox.hwnd, "CustomBGBrush")
 End If
 ' Create a pattern brush from our bitmap and store its handle against
 ' the textbox's handle
 SetProp aTxtBox.hwnd, "CustomBGBrush", CreatePatternBrush(aTempBmp)
 ' Clean up our temporary DC and bitmap resources
 DeleteDC aTempDC
 DeleteObject aTempBmp
 
 ' Replace the original 1x1 bitmap, releasing the form's picture
 SelectObject picDC, picBmp
 ' Clean up our picture DC and the 1x1 bitmap that was created with it
 DeleteDC picDC
 DeleteObject picBmp
 ' Release the screen's DC back to the system... forgetting to do this
 ' causes a nasty memory leak.
 ReleaseDC 0, screenDC
 
End Sub
 
Private Sub DrawButton(ByVal hwnd As Long, ByVal hDC As Long, rct As RECT, ByVal nState As Long)

  Dim P   As POINTAPI
 
  Dim s   As String
 
  Dim hbr   As Long
 
  Dim hpen   As Long
 
 
 Dim CustomBGBrush As Long
 CustomBGBrush = GetProp(hwnd, "CustomBGBrush")
 'hbr = CreateSolidBrush(GetSysColor(COLOR_BTNFACE))    ' RGB(231, 231, 231)
  hbr = GetStockObject(NULL_BRUSH)
 'hbr = CustomBGBrush
 
 
 SelectObject hDC, hbr
 
 FillRect hDC, rct, hbr
 
 DeleteObject hbr
 
 
 
  ' 画文字时背景为透明状
 
 SetBkMode hDC, TRANSPARENT
 
  ' 得到Button的Caption
 
 s = String$(255, "   ")
 
 GetWindowText hwnd, s, 255
 
 s = Trim$(s)
 
  ' 根据Button的Enabled状态进行重画
 
  If (nState And ODS_DISABLED) = ODS_DISABLED Then
 
  ' 画外围灰框
 
 hbr = CreateSolidBrush(RGB(132, 130, 132))
 
 SelectObject hDC, hbr
 
 FrameRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画内侧3D效果->亮色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(255, 255, 255))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 1, rct.Top + 1
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Left + 1, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画内侧3D效果->暗色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(189, 190, 189))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Bottom - 2, P
 
 LineTo hDC, rct.Right - 1, rct.Bottom - 2
 
 MoveToEx hDC, rct.Right - 2, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 2, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画阴影文字
 
 rct.Left = rct.Left + 1
 
 rct.Right = rct.Right + 1
 
 rct.Bottom = rct.Bottom + 1
 
 rct.Top = rct.Top + 1
 
 SetTextColor hDC, GetSysColor(COLOR_BTNHIGHLIGHT)
 
 DrawText hDC, s, LenB(StrConv(s, vbFromUnicode)), rct, DT_CENTER Or DT_SINGLELINE Or DT_VCENTER
 
 rct.Left = rct.Left - 1
 
 rct.Right = rct.Right - 1
 
 rct.Bottom = rct.Bottom - 1
 
 rct.Top = rct.Top - 1
 
 SetTextColor hDC, GetSysColor(COLOR_GRAYTEXT)
 
 DrawText hDC, s, LenB(StrConv(s, vbFromUnicode)), rct, DT_CENTER Or DT_SINGLELINE Or DT_VCENTER
 
  Exit Sub
 
  End If
 
  ' 按下Button时重画
 
  If (nState And ODS_SELECTED) = ODS_SELECTED Then
 
  ' 画内部区域颜色
 
 'hbr = CreateSolidBrush(RGB(156, 186, 222))
 hbr = CustomBGBrush
 ' hbr = GetStockObject(NULL_BRUSH)
 'SelectObject hDC, hbr
 
 FillRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画外围灰框
 
 hbr = CreateSolidBrush(RGB(99, 125, 165))
 
 SelectObject hDC, hbr
 
 FrameRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画内侧3D效果->亮色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(123, 158, 206))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 1, rct.Top + 1
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Left + 1, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画内侧3D效果->暗色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(181, 203, 231))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Bottom - 2, P
 
 LineTo hDC, rct.Right - 1, rct.Bottom - 2
 
 MoveToEx hDC, rct.Right - 2, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 2, rct.Bottom - 1
 
 DeleteObject hpen
 
 
 
 rct.Left = rct.Left + 1
 
 rct.Right = rct.Right + 1
 
 rct.Bottom = rct.Bottom + 1
 
 rct.Top = rct.Top + 1
 
 SetTextColor hDC, GetSysColor(COLOR_BTNTEXT)
 
 DrawText hDC, s, LenB(StrConv(s, vbFromUnicode)), rct, DT_CENTER Or DT_SINGLELINE Or DT_VCENTER
 
  Exit Sub
 
  End If
 
  ' Button得到焦点时重画
 
  If (nState And ODS_FOCUS) = ODS_FOCUS Then
 
  ' 画内部区域颜色
 
 'hbr = CreateSolidBrush(RGB(173, 203, 239))
 hbr = CustomBGBrush
 'hbr = GetStockObject(NULL_BRUSH)
 
 'SelectObject hDC, hbr
 
 FillRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画外围灰框
 
 hbr = CreateSolidBrush(RGB(107, 138, 181))
 
 SelectObject hDC, hbr
 
 FrameRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画内侧3D效果->亮色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(198, 223, 247))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 1, rct.Top + 1
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Left + 1, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画内侧3D效果->暗色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(132, 174, 222))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Bottom - 2, P
 
 LineTo hDC, rct.Right - 1, rct.Bottom - 2
 
 MoveToEx hDC, rct.Right - 2, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 2, rct.Bottom - 1
 
 DeleteObject hpen
 
 
 
 SetTextColor hDC, GetSysColor(COLOR_BTNTEXT)
 
 DrawText hDC, s, LenB(StrConv(s, vbFromUnicode)), rct, DT_CENTER Or DT_SINGLELINE Or DT_VCENTER
 
  Else
 
  ' 画外围灰框
 
 hbr = CreateSolidBrush(RGB(132, 130, 132))
 
 SelectObject hDC, hbr
 
 FrameRect hDC, rct, hbr
 
 DeleteObject hbr
 
  ' 画内侧3D效果->亮色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(255, 255, 255))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 1, rct.Top + 1
 
 MoveToEx hDC, rct.Left + 1, rct.Top + 1, P
 
 LineTo hDC, rct.Left + 1, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画内侧3D效果->暗色
 
 hpen = CreatePen(PS_SOLID, 1, RGB(189, 190, 189))
 
 SelectObject hDC, hpen
 
 MoveToEx hDC, rct.Left + 1, rct.Bottom - 2, P
 
 LineTo hDC, rct.Right - 1, rct.Bottom - 2
 
 MoveToEx hDC, rct.Right - 2, rct.Top + 1, P
 
 LineTo hDC, rct.Right - 2, rct.Bottom - 1
 
 DeleteObject hpen
 
  ' 画文字
 
 SetTextColor hDC, GetSysColor(COLOR_BTNTEXT)
 
 DrawText hDC, s, LenB(StrConv(s, vbFromUnicode)), rct, DT_CENTER Or DT_SINGLELINE Or DT_VCENTER
 
  End If

End Sub

' 新的窗口消息处理过程，将被插入到默认处理过程之前

Private Function SubWndProc(ByVal hwnd As Long, ByVal Msg As Long, ByVal wParam As Long, ByVal lParam As Long) As Long

  Dim di   As DRAWITEMSTRUCT
 
  If Msg = WM_DESTROY Then Terminate (hwnd)
 
  ' 处理自画消息
 
  If Msg = WM_DRAWITEM Then
 
 CopyMemory di, ByVal lParam, Len(di)
 
  ' 判断是自画Button
 
  If di.CtlType = ODT_BUTTON Then
 
        DrawButton di.hwndItem, di.hDC, di.rcItem, di.itemState
        
         ' 不返回VB的默认Button绘制过程
        
        SubWndProc = 1
 
  Exit Function
 
  End If
 
  End If
 
  ' 调用默认的窗口处理过程
 
 SubWndProc = CallWindowProc(PrevWndProc, hwnd, Msg, wParam, lParam)

End Function

' 子类化入口

Public Sub Init(hwnd As Long)

 PrevWndProc = SetWindowLong(hwnd, GWL_WNDPROC, AddressOf SubWndProc)

End Sub

' 子类化出口

Public Sub Terminate(hwnd As Long)

  Call SetWindowLong(hwnd, GWL_WNDPROC, PrevWndProc)

End Sub

'FROM VB进行子类化 -CSDN博客
'https://blog.csdn.net/weixin_30855761/article/details/97336269
