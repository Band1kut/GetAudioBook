DeclareModule Slushkin_online
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://slushkin.online/", Slushkin_online::procPtr)

Module Slushkin_online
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
    
    *book\name = RegExp::findOne(site\page, ~"class=\"page__title\"><span itemprop=\"name\">(.*?)</span>", @err)
    If err\error
      *book\name = "ErrorTittle"
    EndIf 
    
    exp$ = ~"itemprop=\"author.*?<a href=(.*?)</span>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    exp$ = ~"itemprop=\"readBy.*?<a href=(.*?)</span>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    *book\decription =  RegExp::findOne(site\page, ~"<div itemprop=\"description\">(.*?)</div>", @err)
    If err\error
      *book\decription = "Не удалось загрузить описание: " +  err\error
    EndIf 
    
    *book\coverURL = RegExp::findOne(site\page, ~"<meta property=\"og:image\" content=\"(.*?)\"", @err)
    If err\error
      *book\coverURL = ""
    EndIf
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 140
; FirstLine = 98
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)