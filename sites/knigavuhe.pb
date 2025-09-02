DeclareModule Knigavuhe
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://knigavuhe.org/", Knigavuhe::procPtr)

Module Knigavuhe
  ; Структура для хранения имен (авторов/чтецов)
  Structure names
    name.s            ; Строка с именем
  EndStructure
  
  Structure covers
    src.s
  EndStructure  
  
  ; Структура данных о книге
  Structure book
    name.s            ; Название книги
    Map authors.names() ; Ассоциативный массив авторов
    Map readers.names() ; Ассоциативный массив чтецов
    cover.s             ; URL основной обложки
    cover_alt.s         ; URL альтернативной обложки
    url.s               ; URL книги
  EndStructure
  
  ; Структура данных аудиофайла
  Structure audio
    title.s           ; Название трека
    url.s             ; URL трека
  EndStructure
  
  ; Основная структура данных приложения
  Structure bookKVU
    id.i              ; Идентификатор
    book.book         ; Данные книги
    List playlist.audio()       ; Основной плейлист
    List merged_playlist.audio(); Альтернативный плейлист
    List covers.covers()
  EndStructure
  
  Structure page
    html.s            ; HTML-код страницы
  EndStructure
  
  Global bookKVU.bookKVU, *mainBook.bookData
  
  Procedure.s checkUrl(url$)
    ProcedureReturn ReplaceString(url$, "https://m.", "https://")
  EndProcedure
  
  Procedure.b prepareJSON(json$)
    If ParseJSON(0, json$)
      ExtractJSONStructure(JSONValue(0), @bookKVU, bookKVU)
      FreeJSON(0)
      ProcedureReturn #True
    EndIf 
    ProcedureReturn #False
  EndProcedure
  
  Procedure.s getAuthors(Map tMap.names())
    Protected authors$
    ResetMap(tMap())
    While NextMapElement(tMap())
      If Len(authors$) > 0
        authors$ + ", " + tMap()\name  ; Добавляем разделитель для нескольких имен
      Else
        authors$ = tMap()\name         ; Первое имя в списке
      EndIf
    Wend
    ProcedureReturn authors$
  EndProcedure
    
  Procedure.s getAltCover()
    FirstElement(bookKVU\covers())
    CreateRegularExpression(0, "\?\d")
      ProcedureReturn ReplaceRegularExpression(0, bookKVU\covers()\src, "")
  EndProcedure
  
  Procedure.s processPage(*page.page, *err.err)
    Protected json$, author$, reader$
    ; Ищем JSON данные в HTML
    json$ = RegExp::findOne(*page\html, "BookController\.enter\((.*?\})\);", *err)
    
    If *err\error
      ProcedureReturn *err\error
    EndIf 
    
    
    If json$
      If Not prepareJSON(json$)  ; Парсим JSON
        ProcedureReturn ~"Не удалось обработать JSON:\n" + json$
      EndIf 
      
      *mainBook\name = bookKVU\book\name
      
      *mainBook\coverURL = getAltCover()
      
      *mainBook\authors = getAuthors(bookKVU\book\authors())
      
      *mainBook\readers = getAuthors(bookKVU\book\readers())
      
      *mainBook\decription = RegExp::findOne(*page\html, ~"bookDescription\">(.+?)" + "<\/div>", *err)
      
      If *err\error
        *mainBook\decription = "ErrorDescription"
      EndIf 
      
      ForEach bookKVU\playlist()
        AddElement(*mainBook\playList())
        *mainBook\playList()\nameFile = bookKVU\playlist()\title
        *mainBook\playList()\url = bookKVU\playlist()\url
      Next      
      
      ForEach bookKVU\merged_playlist()
        AddElement(*mainBook\altPlayList())
        *mainBook\altPlayList()\nameFile = bookKVU\merged_playlist()\title
        *mainBook\altPlayList()\url = bookKVU\merged_playlist()\url
      Next
      
    Else
      ProcedureReturn ~"Не удалось получить JSON:\n" + json$
    EndIf
    
    ProcedureReturn ""
  EndProcedure
  
  Procedure process(*bookData.bookData)
    Protected error$, page.page, err.err
    
    *mainBook = *bookData
    
    *bookData\url = checkUrl(*bookData\url)
    
    page\html = GetHTML::downloadPage(*bookData\url, @err, "", *bookData\cookie("https://knigavuhe.org/"))
    
    If err\error
      *bookData\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ResetStructure(@bookKVU, bookKVU)
      ProcedureReturn 
    EndIf 
    
    If FindString(page\html, ~"<div class=\"book_buy_wrap\">")
      *bookData\procErr = ~"Ознакомительный фрагмент книги\nПопробуйте другой сайт"
      ResetStructure(@bookKVU, bookKVU)
      ProcedureReturn 
    EndIf 
    
    *bookData\procErr = processPage(@page, @err)
    
    ResetStructure(@bookKVU, bookKVU)
  EndProcedure
  
EndModule


; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 137
; FirstLine = 108
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)