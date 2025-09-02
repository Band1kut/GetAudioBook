Procedure runDownThread()
  If Not downloading
    CreateThread(@StartDownloading(), 0)  ; Запускаем в отдельном потоке
  EndIf
EndProcedure

Procedure runYaSearch()
  If GetGadgetText(#npt_search)
    yaSearch(GetGadgetText(#npt_search))
  EndIf
EndProcedure

Procedure openUrlBrowser(url$)
    RunProgram(url$)
;   ShellExecute_(0, "open", url$, "", "", #SW_SHOWNORMAL)
EndProcedure

Procedure prosessSupport()
  Static supportUrl$
  
  If Not Len(supportUrl$)
    supportUrl$ = getSupportURL()
  EndIf 
  
  openUrlBrowser(supportUrl$)
EndProcedure

Procedure enterPressed(activeGadget)
  Select activeGadget
      
    Case #npt_search
      runYaSearch()
      
    Case #npt_url       
      runDownThread()
      
  EndSelect
EndProcedure

Procedure processEventsMenu(menuEvent)
  Select menuEvent
      
    Case  #short_search
      enterPressed( GetActiveGadget())
      
    Default
      openUrlBrowser("https://"+GetMenuItemText(#sites_menu, menuEvent))
  EndSelect
  
EndProcedure

Procedure processBtn_down()
  If downloading
    stop = 1  ; Прерываем загрузку
    ProcedureReturn
  EndIf 
  runDownThread()     
EndProcedure

Procedure processNpt_url(eventType)
  If eventType = #PB_EventType_Change
    If FindString(GetGadgetText(#npt_url), "https://", 1, #PB_String_NoCase)
      DisableGadget(#btn_down, #False)
    Else
      DisableGadget(#btn_down, #True)
    EndIf 
    
  EndIf
EndProcedure

Procedure showSitesList()
  Protected x, y
  x = DesktopScaledX(WindowX(#main_window)+WindowWidth(#main_window)+5)
  y = DesktopScaledY(WindowY(#main_window))
  DisplayPopupMenu(#sites_menu,  WindowID(#main_window), x, y)
  
EndProcedure

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 16
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)