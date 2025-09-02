DeclareModule Audioknigi_pro
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://audioknigi.pro/", Audioknigi_pro::procPtr)

Module Audioknigi_pro
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData
  
  Procedure.b getPlayList(*site.site, *err.err)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected encodedStr$, json$, NewList tmpPL.tmp(), exp$ = ~"file:\"(.*?playlist.txt.php)"
    
    encodedStr$  = RegExp::findOne(*site\page, ~"file:strDecode\\(\"(.*?)\"\\)}\\);", *err)
    
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    json$ = Utils::strDecode(encodedStr$) 
    
    If ParseJSON(0, json$)
      ExtractJSONList(JSONValue(0), tmpPL())
      FreeJSON(0)
      
      ForEach tmpPL()
        AddElement(*book\playList())
        *book\playList()\nameFile = tmpPL()\title
        *book\playList()\url = tmpPL()\file
;         Debug tmpPL()\file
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
;     *book\refererURL = "https://audioknigi.pro/"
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
    
    exp$ = ~"<span itemprop=\"author\">(.*?)</span></li>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    exp$ = ~"<span itemprop=\"readBy\">(.*?)</span></li>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    *book\decription =  RegExp::findOne(site\page, ~"itemprop=\"description\">(.*?)</div>", @err)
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
; CursorPosition = 31
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)