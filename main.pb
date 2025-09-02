; Перечисление идентификаторов окон
Enumeration FormWindow
  #main_window
EndEnumeration

; Перечисление идентификаторов элементов интерфейса
Enumeration FormGadget
  #npt_search
  #npt_url          ; Поле ввода URL
  #npt_path         ; Поле ввода пути сохранения
  #btn_path         ; Кнопка выбора пути
  #lbl_authors      ; Метка "Автор(ы)"
  #lbl_readers      ; Метка "Чтец(ы)"
  #progress_bar     ; Прогресс-бар загрузки
  #src_book_name    ; Поле отображения названия книги
  #src_authors      ; Поле отображения авторов
  #src_readers      ; Поле отображения чтецов
  #src_info         ; Информационное поле (статус)
  #tracker          ; Трекер загрузки (размер файла)
  #btn_down         ; Кнопка скачивания/прерывания
  #link_help
  #btn_search
  #site_list
  #sites_menu
EndEnumeration

#short_search = 101


IncludeFile "structures\err.pb"
IncludeFile "structures\bookData.pb"
IncludeFile "structures\bookcs_conf.pb"

Global NewMap cookieMap.s(), NewMap bcMap.b_conf(), stop.b, downloading,b

XIncludeFile "utils.pb"
XIncludeFile "parse.pb"
XIncludeFile "gui.pb"
XIncludeFile "filesystem.pb"
XIncludeFile "inet.pb"

XIncludeFile "sites\knigavuhe.pb"
XIncludeFile "sites\audiokniga_online.pb"
XIncludeFile "sites\audioknigi_pro.pb"
XIncludeFile "sites\bookish_site.pb"
XIncludeFile "sites\uknig_com.pb"
XIncludeFile "sites\slovushko_com.pb"
XIncludeFile "sites\audiokniga_one.pb"
XIncludeFile "sites\knizhin_net.pb"
XIncludeFile "sites\book_zvuk_ru.pb"
XIncludeFile "sites\vseaudioknigi_com.pb"
XIncludeFile "sites\lis10book_com.pb"
XIncludeFile "sites\izib_uk.pb"
XIncludeFile "sites\knigi_audio_com.pb"
XIncludeFile "sites\knigimp3_com.pb"
XIncludeFile "sites\audioknigi_fun.pb"
XIncludeFile "sites\slushkin_online.pb"

XIncludeFile "processor.pb"
XIncludeFile "process_events_dui.pb"

fillSitesMenu()
; Основной цикл программы
Openmain_window()

;✔ https://knigavuhe.org/
;✔ https://audiokniga-online.ru/
;✔ https://bookish.site/
;✔ https://uknig.com/
;✔ https://slovushko.com/
;✔ https://audiokniga.one/
;✔ https://knizhin.net/
;✔ https://book-zvuk.ru/
;✔ https://vseaudioknigi.com/
;✔ https://lis10book.com/
;✔ https://knigi-audio.com/
;✔ https://knigimp3.com/
;✔ https://slushkin.online/
;--
;✔ https://audioknigi.pro/
;✔ https://audioknigi.fun/
;--
;https://slushkinvsem.ru/
;✔ https://izib.uk/
;https://akniga.org/

Repeat
  Define event = WaitWindowEvent()
  Select event
    Case #PB_Event_Menu
      processEventsMenu( EventMenu())      
      
    Case #PB_Event_Gadget
      gadget = EventGadget()
      Select gadget
        Case #btn_path
          path_button()
          
        Case #link_help
          prosessSupport()
          
        Case  #btn_search
          runYaSearch()
          
        Case  #npt_url
          processNpt_url( EventType())  
          
        Case #site_list
          showSitesList()
          
        Case #btn_down
          processBtn_down()
          
      EndSelect
      
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
CloseWindow(0)

End
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 84
; FirstLine = 42
; EnableXP
; Compiler = 