DeclareModule Bookish_site
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://bookish.site/", Bookish_site::procPtr)

Module Bookish_site
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData
  
  Procedure.s debaseURL(baseStr$)
    Protected *buffer, size
    
    baseStr$ = ReplaceString(baseStr$, "/engine/go.php?url=", "")
    
    *buffer = AllocateMemory(Len(baseStr$) * 2)
    size = Base64Decoder(baseStr$, *buffer, MemorySize(*buffer))
    
    If size > 0
      ProcedureReturn PeekS(*buffer, -1, #PB_UTF8)
    Else
      ProcedureReturn ""
    EndIf
  EndProcedure
  
  
  Procedure.b getPlayList(*site.site, *err.err)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected debase.b, encodedStr$, json$, NewList tmpPL.tmp();, exp$ = ~"file:\"(.*?playlist.txt.php)"
    json$ = RegExp::findOne(*site\page, "new Playerjs\({[^}]*file:(.*?}])", *err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    json$  = ReplaceString(json$, "'", ~"\"", 0, 1, -1)
    
    If FindString(json$, "/engine/go.php?url=")
      debase = #True
    EndIf 
    
    
    If ParseJSON(0, json$)
      ExtractJSONList(JSONValue(0), tmpPL())
      FreeJSON(0)
      
      ForEach tmpPL()
        AddElement(*book\playList())
        
        If debase
          *book\playList()\url = debaseURL(tmpPL()\file)
;           Debug(*book\playList()\url)
        Else
        *book\playList()\url = tmpPL()\file
        EndIf
        *book\playList()\nameFile = tmpPL()\title
        
        
        
      Next
      
      FreeList(tmpPL())
    Else
      *err\error = "Ошибка парсинга AKO плейлиста: " + JSONErrorMessage() + " позиция: " + JSONErrorPosition()
      ProcedureReturn #False
    EndIf
    
    ProcedureReturn #True
  EndProcedure
  
  Procedure.s getAutors(*site.site, exp$, *err.err)
    Protected NewList resiltList.s(), authors$
    
    authors$ = RegExp::findOne(*site\page, exp$, *err)
    If *err\error
      FreeList(resiltList())
      ProcedureReturn *err\error
    EndIf
    
    exp$ = ~">(.*?)</a>"
    RegExp::findMany(authors$, exp$, resiltList(), *err)
    If *err\error
      FreeList(resiltList())
      ProcedureReturn *err\error
    EndIf
    
    authors$ = utils::mergeStrings(resiltList())
    
    FreeList(resiltList())
    ProcedureReturn authors$
  EndProcedure
  
  Procedure process(*bookData.bookData)
    
    Protected site.site, err.err, exp$
    *book = *bookData
    
    site\page = GetHTML::downloadPage(*book\url, @err)
    If err\error
      ResetStructure(@site, site)
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If Not getPlayList(@site, @err)
      ResetStructure(@site, site)
      *book\procErr = "не удалось получить плейлист"
      ProcedureReturn 
    EndIf 
    
    *book\name = RegExp::findOne(site\page, ~"<meta property=\"og:title\" content=\"(.*?)\">", @err)
    If err\error
      *book\name = "ErrorTittle"
    EndIf 
    
    exp$ = "<li><span>Автор:</span>(.*?)</li>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    exp$ = "<li><span>Читает:</span>(.*?)</li>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    *book\decription =  RegExp::findOne(site\page, ~"<div class=\"ftext full-text.*?\">(.*?)</div>", @err)
    If err\error
      *book\decription = "Не удалось загрузить описание: " +  err\error
    EndIf 
    
    *book\coverURL = RegExp::findOne(site\page, ~"<meta property=\"og:image\" content=\"(.*?)\">", @err)
    If err\error
      *book\coverURL = ""
    EndIf
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 60
; FirstLine = 35
; Folding = --
; EnableXP
; Compiler = 