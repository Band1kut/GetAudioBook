Procedure Openmain_window(x = 0, y = 0, width = 504, height = 335)
  OpenWindow(#main_window, x, y, width, height, "GetAudioBook", #PB_Window_SystemMenu | #PB_Window_ScreenCentered);🔎
  HyperLinkGadget(#link_help, 114, 310, 276, 20, "Сообщить об ошибке/Поддержать разработчика", RGB(60,179,113), #PB_HyperLink_Underline)
  GadgetToolTip(#link_help , "Ссылка на группу поддержки в Telegram")
  SetGadgetColor(#link_help, #PB_Gadget_FrontColor,RGB(25,105,225))
  
  FrameGadget(#PB_Any, 8, 8, 488, 48, "Поиск книги по названию")
  StringGadget(#npt_search, 16, 24, 432, 24, "")
  GadgetToolTip(#npt_search, "Будет сформирована ссылка на поиск по поддерживаемым сайтам")
  
  ButtonGadget(#btn_search, 456, 24, 32, 24, "🔍︎")
  GadgetToolTip(#btn_search, "Поисковая ссылка откроется в браузере")
  
  FrameGadget(#PB_Any, 8, 56, 488, 48, "Ссылка")
  StringGadget(#npt_url, 16, 72, 460, 24, "")
  GadgetToolTip(#npt_url, "Вставить ссылку и нажать кнопку скачать")
  
  HyperLinkGadget(#site_list, 479, 75, 12, 20, "❓", RGB(25,105,225))
  GadgetToolTip(#site_list, "Список поддерживаемых сайтов")
  
  FrameGadget(#PB_Any, 8, 112, 488, 48, "Папка для сохранения книги")
  StringGadget(#npt_path, 16, 128, 432, 24, "")
  GadgetToolTip(#npt_path, "По этому пути будет создана папка с книгой")
  
  ButtonGadget(#btn_path, 456, 128, 32, 24, "📁")
  GadgetToolTip(#btn_path, "Выбрать папку")
  
  TextGadget(#PB_Any, 16, 176, 64, 20, "Название:", #PB_Text_Right)
  TextGadget(#lbl_authors, 16, 200, 64, 20, "Автор:", #PB_Text_Right)
  TextGadget(#lbl_readers, 16, 224, 64, 20, "Чтец:", #PB_Text_Right)
  TextGadget(#src_book_name, 88, 176, 400, 20, "")
  TextGadget(#src_authors, 88, 200, 312, 20, "")
  TextGadget(#src_readers, 88, 224, 312, 20, "")
  TextGadget(#src_info, 16, 256, 314, 20, "")
  TextGadget(#tracker, 330, 256, 158, 20, "", #PB_Text_Right)
  
  ButtonGadget(#btn_down, 408, 208, 80, 28, "Скачать")
  DisableGadget(#btn_down, #True)
  
  ProgressBarGadget(#progress_bar, 16, 288, 472, 20, 0, 100)
  
  AddKeyboardShortcut(#main_window, #PB_Shortcut_Return, #short_search)
  
  ; Устанавливаем путь по умолчанию
  SetGadgetText(#npt_path, GetEnvironmentVariable("USERPROFILE") + "\Music\")
EndProcedure

Procedure fillSitesMenu()
  Protected c, NewList tmpList.s()
  
  ForEach bcMap()
    AddElement(tmpList()) : tmpList() = StringField(MapKey(bcMap()), 3, "/")
  Next
  
  SortList(tmpList(), #PB_Sort_Ascending|#PB_Sort_NoCase)
  
  If CreatePopupMenu(#sites_menu)
    ForEach tmpList()
      c+1
    MenuItem(c, tmpList())
    Next
  EndIf 
EndProcedure


Procedure disableGui(state)
  DisableGadget(#npt_url, state)
  DisableGadget(#npt_path, state)
  DisableGadget(#btn_path, state)
;   DisableGadget(#npt_search, state)
;   DisableGadget(#btn_search, state)
EndProcedure
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 17
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)