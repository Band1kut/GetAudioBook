

Procedure.s clearTags(text$)
  CreateRegularExpression(0, "<.*?>")
  ProcedureReturn  ReplaceRegularExpression(0, text$, " ")  ; Удаляем HTML-теги
EndProcedure

Procedure fillBookInfoGui(*bookData.bookData)
  SetGadgetText(#src_book_name, *bookData\name)
  
  SetGadgetText(#src_authors, *bookData\authors) 
  If FindString(*bookData\authors, ",")
    SetGadgetText(#lbl_authors, "Авторы:")
  Else
    SetGadgetText(#lbl_authors, "Автор:")
  EndIf 
  
  SetGadgetText(#src_readers, *bookData\readers) 
  If FindString(*bookData\readers, ",")
    SetGadgetText(#lbl_readers, "Цтецы:")
  Else
    SetGadgetText(#lbl_readers, "Чтец:")
  EndIf 
  
EndProcedure

Procedure.s getDescription(*bookData.bookData)
  Protected text$, descripton$  
  
  text$ = "Название: " + *bookData\name + ~"\n"
  
  text$ + GetGadgetText(#lbl_authors) + " " + *bookData\authors + ~"\n"
  
  text$ + GetGadgetText(#lbl_readers) + " " + *bookData\readers + ~"\n\nОписание:\n"
  
  text$ + DecodeHtmlEntities(clearTags(*bookData\decription) + ~"\n\n")
  
  text$ + ~"\n\n" + GetGadgetText(#npt_url)
  ProcedureReturn text$
EndProcedure

Procedure.s getPartString(s$, sep$, idx=0)
  Protected c
  s$ = RTrim(s$, sep$)
  c = CountString(s$, sep$)
  
  If idx = -1
    ProcedureReturn StringField(s$, c+1, sep$)  ; Последняя часть
  ElseIf idx = 0
    ProcedureReturn s$                          ; Вся строка
  EndIf 
  
  ProcedureReturn StringField(s$, c+1, sep$)    ; Конкретная часть
EndProcedure

; Итерация по плейлисту и загрузка треков
Procedure.s iterPlaylist(path$, List pl.pList(), referer$="")
  Protected name_file$, path_file$, count, total$, error$, ext$, url$, size_file, _or$ = " or "
  total$ = Str(ListSize(pl()))
  
  If Not ListSize(pl())
    ProcedureReturn "Список пуст"
  EndIf 
  
  ResetList(pl())
  ForEach pl()
    If stop
      error$ = "Загрузка прервана"
      Break
    EndIf 
    
;     Debug pl()\url
    
    count +1
    SetGadgetText(#src_info, Str(count) + "/" + total$ + " " + pl()\nameFile)
    
    ext$ = "."+getPartString(pl()\url, ".", -1)
    
    If Len(ext$) > 4
      ext$ = ".mp3"
    EndIf 
    
    name_file$ = Str(count)+". "+SanitizePath(pl()\nameFile + ext$)
    
    
    
    path_file$ = path$ + name_file$
    
    orCount = CountString(pl()\url, _or$) + 1
    
    
    For i = 1 To orCount+1
      url$ = StringField(pl()\url, i, _or$)
      url$ = URLEncoder(url$)
      
      size_file = getFileSize(url$, referer$)
      If size_file > 500000
        Break
      EndIf 
    Next
    
    ; Пропускаем уже скачанные файлы
    If fileExists(path$, name_file$, size_file)
      SetGadgetText(#tracker, "Уже скачан")
      Continue
    EndIf 
    
    ; 3 попытки скачивания
    For i=1 To 3
      
      If referer$
        error$ = downRefererFile(url$, path_file$, size_file, referer$)
      Else
        error$ = downFile(url$, path_file$, size_file)
      EndIf
      
      
      If Len(error$) = 0
        Break
      EndIf 
      SetGadgetText(#tracker, "Попытка " + Str(i))
    Next
    
    If Len(error$) <> 0
      error$ + ~"\n" + "Скачано " + Str(count-1) + " аудиофайлов из " + total$
      Break
    EndIf 
  Next
  ProcedureReturn error$
EndProcedure

; Основная процедура загрузки плейлиста
Procedure.s downPlaylist(path$, *bookData.bookData)
  Protected error$
  
  ; Пробуем основной плейлист
  error$ = iterPlaylist(path$, *bookData\playList(), *bookData\refererURL)
  If Len(error$) = 0 Or stop
    ProcedureReturn error$
  EndIf 
  
  If Not ListSize(*bookData\altPlayList())
    ProcedureReturn error$
  EndIf 
  
  ; Если ошибка - пробуем альтернативный плейлист
  error$ + ~"\n\n Загрузка нечнется заново из альтернативного источника"
  MessageRequester("Ошибка", error$, #PB_MessageRequester_Error)
  
  delFilesByExt(path$, "*.mp3")
  
  error$ = iterPlaylist(path$, *bookData\altPlayList(), *bookData\refererURL)
  
  If Len(error$) <> 0
    error$ + ~"\n\n Загрузка невозможна из обоих источников :(\n Попробуйте другой сайт"
  EndIf 
  
  ProcedureReturn error$
EndProcedure

Procedure.s prepareUrlMob(url$)
  url$ = ReplaceString(url$, "https://m.", "https://", #PB_String_NoCase, 1, 1)
  ProcedureReturn ReplaceString(url$, "https://pda.", "https://", #PB_String_NoCase, 1, 1)
EndProcedure

; Основная процедура загрузки книги
Procedure download_book(*bookData.bookData)
  Protected path$, error$, coockie$, procPtr
  
  If Len(GetGadgetText(#npt_path)) = 0
    MessageRequester("Ошибка", "Некоректный путь к папке", #PB_MessageRequester_Error)
    ProcedureReturn
  EndIf
  
  
  
  *bookData\url = prepareUrlMob( GetGadgetText(#npt_url))
  procPtr = getProcPtr(*bookData\url);
  If procPtr
    sem = CreateSemaphore()
    th = CreateThread(@visualParse(), sem)
    CallFunctionFast(procPtr, *bookData)
    SignalSemaphore(sem)
    WaitThread(th)
    error$ = *bookData\procErr
  Else
    error$ = "Сайт не поддерживается, или некорректный URL :("
  EndIf 
  
  
  If error$
    MessageRequester("Ошибка", error$, #PB_MessageRequester_Error)
    ProcedureReturn
  EndIf    
  
  SetGadgetText(#src_info, "Загрузка страницы")
  
  ; Подготавливаем директорию
  path$ = prepareDir(*bookData\name)
  
  ; Загружаем обложку (если еще не существует)
  If Not fileExists(path$, "cover.jpg")
    SetGadgetText(#src_info, "Загрузка обложки")
    
    coockie$ = *bookData\cookie(*bookData\refererURL)
    
    If coockie$
      error$ = downRefererFile(*bookData\coverURL, path$ +"cover."+ getPartString(*bookData\coverURL, ".", -1), 0, "", coockie$)
    Else
      error$ = downFile(*bookData\coverURL, path$ +"cover."+ getPartString(*bookData\coverURL, ".", -1))
    EndIf
    
    ; Пробуем альтернативный URL обложки
    
    If error$ <> ""
      MessageRequester("Предупреждение", ~"Не удалось загрузить обложку: \n" + error$, #PB_MessageRequester_Warning)
    EndIf 
;     SetGadgetText(#tracker, "Готово")
  EndIf 
  
  SetGadgetText(#btn_down, "Прервать")
  
  fillBookInfoGui(*bookData)
  
  ; Создаем файл описания (если еще не существует)
  If Not fileExists(path$, "Description.txt")
    SetGadgetText(#src_info, "Создание файла описания")
    descripton$ = getDescription(*bookData)
    updateDecription(path$+"Description.txt", descripton$)
;     SetGadgetText(#tracker, "Готово")
  EndIf 
  
  ; Загружаем плейлист
  error$ = downPlaylist(path$, *bookData)
  SetGadgetText(#tracker, "")
  SetGadgetText(#btn_down, "Скачать")
  
  If Not stop And Not Len(error$)
    SetGadgetText(#npt_url, "")
  EndIf 
  
  ; Выводим результат загрузки
  If Len(error$) <> 0
    If stop
      MessageRequester("Предупреждение", error$, #PB_MessageRequester_Warning)
    Else
      MessageRequester("Ошибка", error$, #PB_MessageRequester_Error)
    EndIf     
  Else
    If #PB_MessageRequester_Yes = MessageRequester("Done!", ~"Загрузка успешно завершена\nОткрыть папку с книгой?", #PB_MessageRequester_Info|#PB_MessageRequester_YesNo )
      RunProgram("explorer.exe", ~"\"" + path$ +~"\"", "")
    EndIf
  SetGadgetText(#src_book_name, "")
  SetGadgetText(#src_authors, "")
  SetGadgetText(#src_readers, "")
  SetGadgetText(#src_info, "")
  SetGadgetText(#tracker, "")
  EndIf
EndProcedure

; Запуск загрузки в отдельном потоке
Procedure StartDownloading(o)
  Protected bookData.bookData
  
  downloading = 1
  stop = 0
  
  disableGui(#True)
  
  If Not MapSize(cookieMap())
    getCookies()
  EndIf 
  
  CopyMap(cookieMap(), bookData\cookie())
  
  download_book(@bookData)
  
  ResetStructure(@bookData, bookData)
  
  downloading = 0
  stop = 0
  disableGui(#False)
EndProcedure
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 237
; FirstLine = 203
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)