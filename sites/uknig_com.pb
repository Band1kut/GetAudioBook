DeclareModule Uknig_com
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://uknig.com/", Uknig_com::procPtr)

Module Uknig_com
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData  
  
  Procedure.b getPlayList(*site.site, *err.err)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected json$, URLPlaylist$, NewList tmpPL.tmp()
    
    URLPlaylist$ = RegExp::findOne(*site\page, ~"new Playerjs.*?file:\"(.*?)\"", *err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    json$ = GetHTML::downloadPage(URLPlaylist$, *err.err)
    
    If ParseJSON(0, json$)
      ExtractJSONList(JSONValue(0), tmpPL())
      FreeJSON(0)
      
      ForEach tmpPL()
        AddElement(*book\playList())
        *book\playList()\url = tmpPL()\file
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
    *book\refererURL = "https://uknig.com/"
    
    site\page = GetHTML::downloadPage(*book\url, @err)
    If err\error
      ResetStructure(@site, site)
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If FindString(site\page, ~"<div class=\"alert-info\">") Or FindString(site\page, ~"<div class=\"alert-danger\">")
      *book\procErr = ~"Ознакомительный фрагмент\nили заблокировано правобладателем:(\nПопробуйте другой сайт"
      ProcedureReturn 
    EndIf
    
    If Not getPlayList(@site, @err)
      ResetStructure(@site, site)
      *book\procErr = "не удалось получить плейлист"
      ProcedureReturn 
    EndIf 
    
    *book\name = RegExp::findOne(site\page, ~"<h1 itemprop=\"name\">(.*?)</h1>", @err)
    If err\error
      *book\name = "ErrorTittle"
    EndIf 
    
    exp$ = "book-main-info[\s\S]*?Автор:([\s\S]*?)<\/div>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    exp$ = "</i> Читает([\s\S]*?)<\/div>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    *book\decription =  RegExp::findOne(site\page, ~"<div class=\"description\">(.*?)</div>", @err)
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


;search
; rawQ$ = "следователь по особо секретным делам"
; rawQ$ = "гробовщик"
; q$ = URLEncoder(rawQ$)
; url$ = "https://uknig.com/?q="+q$
; Debug url$
; HttpRequest = HTTPRequest(#PB_HTTP_Get, url$)
; If HttpRequest
;   Debug "StatusCode: " + HTTPInfo(HTTPRequest, #PB_HTTP_StatusCode)
;   html$ =  HTTPInfo(HTTPRequest, #PB_HTTP_Response)
;   ;     Debug html$
;   FinishHTTP(HTTPRequest)
; Else
;   Debug "Ошибка создания запроса"
; EndIf
; 
; ;Book
; exp$ = ~"<div class=\"media\">(.*?)<div class=\"panel-body\">"
; Debug findMany(html$, exp$, resList())
; 
; expTitle$ = ~"class=\"book-title\".*?>(.*?)</a>"
; 
; ForEach resList()
;   title$ = findOne(resList(), expTitle$)
;   
;   
;   If Not FindString(title$, rawQ$, 1, #PB_String_NoCase )
;     Debug "NEXT "+title$
;     Continue
;   EndIf 
;   
;   ;Title
;   Debug title$
;   
;   ;Cover
;   exp$ = "url\((.*?jpg)"
;   Debug findOne(resList(), exp$)
;   
;   ;Author
;   exp$ = ~"book-author\">(.*?)</div>"
;   Debug findOne(resList(), exp$)
;   
;   ;Reader
;   exp$ = ~"book-reader\">(.*?)</div>"
;   Debug findOne(resList(), exp$)
;   
;   ;Duration
;   exp$ = ~"title=\"Длительность\"></i>(.*?)</div>"
;   Debug findOne(resList(), exp$)
;   
; Next
;   
;   
;   End
;   
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 86
; FirstLine = 57
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)