DeclareModule Audiokniga_online
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://audiokniga-online.ru/", Audiokniga_online::procPtr)

Module  Audiokniga_online
  Structure AKO
    host.s
    page.s
  EndStructure
  
  Global configAKO.AKO\host = "https://audiokniga-online.ru"
  Global *book.bookData
  
  Procedure.s getAKOAuthors(*configAKO.AKO, exp$, *err.err)
    Protected author$, err.err, NewList resultList.s(), first.b = #True
    rawStr$ = RegExp::findOne(*configAKO\page, exp$, *err.err)
    
    If *err\error
      ProcedureReturn author$
    EndIf 
    
    
    exp$ = ~"<a[^>]+>(.*?)</a>"
    RegExp::findMany(rawStr$, exp$, resultList(), *err.err)
    
    If *err\error
      ProcedureReturn author$
    EndIf 
        
    author$ = Utils::mergeStrings(resultList())
    
    FreeList(resultList())
    ClearStructure(*err, err)
    ProcedureReturn author$
  EndProcedure
  
  Procedure.s getAKOtittle(*configAKO.AKO, *err.err)
    Protected exp$ = ~"<h1 class=\"short-title[^>]*>(.*?)</h1>"
    
    ProcedureReturn RegExp::findOne(*configAKO\page, exp$, *err)
  EndProcedure
  
  Procedure.s getAKODescription(*configAKO.AKO, *err.err)
    exp$ =  ~"<div class=\"ftext full-text cleasrfix\">[\\s\\S]*?</h2>[\\s\\S]*?</div>([\\s\\S]*?)</div>"
    
    ProcedureReturn RegExp::findOne(*configAKO\page, exp$, *err)
  EndProcedure
  
  Procedure.s getAKOcover(*configAKO.AKO, *err.err)
    exp$ = ~"<div class=\"fimg img-wide\">[\\s\\S]*?<img data-src=\"(/uploads/posts.*?)\""
    
    ProcedureReturn RegExp::findOne(*configAKO\page, exp$, *err)
  EndProcedure
  
  Procedure.b getAKOplayList(*configAKO.AKO, *err.err)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected pathToPlayList$, json$, NewList tmpPL.tmp(), exp$ = ~"file:\"(.*?playlist.txt.php)"
    
    pathToPlayList$ = RegExp::findOne(*configAKO\page, exp$, *err)  
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    json$ = GetHTML::downloadPage(*configAKO\host + pathToPlayList$, *err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    If ParseJSON(0, json$)
      ExtractJSONList(JSONValue(0), tmpPL())
      FreeJSON(0)
      
      ForEach tmpPL()
        AddElement(*book\playList())
        *book\playList()\nameFile = tmpPL()\title
        *book\playList()\url = tmpPL()\file
      Next
      
      FreeList(tmpPL())
    Else
      *err\error = "Ошибка парсинга AKO плейлиста: " + JSONErrorMessage() + " позиция: " + JSONErrorPosition()
      ProcedureReturn #False
    EndIf
    
    ProcedureReturn #True
  EndProcedure
  
  
  Procedure process(*bookData.bookData)
    
    Protected err.err, exp$
    *book = *bookData
    
    configAKO\page = GetHTML::downloadPage(*book\url, @err)
    If err\error
      configAKO\page = ""
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If Not getAKOplayList(@configAKO, @err)
      configAKO\page = ""
      *book\procErr = "не удалось получить плейлист"
      ProcedureReturn 
    EndIf 
    
    *book\name = getAKOtittle(@configAKO, @err)
    If err\error
      *book\name = "ErrorTittle"
    EndIf 
    
    exp$ = ~"<li><span[^>]+> Автор:</span>\\s*(.*?)</li>"
    *book\authors = getAKOAuthors(@configAKO, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    exp$ = ~"<li><span[^>]+> Читает: </span>\\s*(.*?)</li>"
    *book\readers = getAKOAuthors(@configAKO, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    *book\decription = getAKODescription(@configAKO, @err)
    If err\error
      *book\decription = "Не удалось загрузить описание"
    EndIf 
    
    *book\coverURL = configAKO\host + getAKOcover(@configAKO, @err)
    If err\error
      *book\coverURL = ""
    EndIf
    
    configAKO\page = ""
  EndProcedure
  
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 97
; FirstLine = 78
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)