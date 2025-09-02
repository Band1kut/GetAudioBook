DeclareModule Audiokniga_one
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://audiokniga.one/", Audiokniga_one::procPtr)

Module Audiokniga_one
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData  
  
  Procedure.b getPlayList(*site.site, *err.err)
    Structure tmp
      title.s
      url.s
    EndStructure
    
    Protected json$, NewList tmpPL.tmp()
    
    json$ = RegExp::findOne(*site\page, ~"playerInit.*?'json', (.*?), '", *err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    If ParseJSON(0, json$)
      ExtractJSONList(JSONValue(0), tmpPL())
      FreeJSON(0)
      
      ForEach tmpPL()
        AddElement(*book\playList())
        *book\playList()\url = tmpPL()\url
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
    
    RegExp::findMany(*site\page, exp$, resiltList(), *err)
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
    
    If FindString(site\page, "playerLitres.js")
      *book\procErr = ~"Ознакомительный фрагмент :(\nПопробуйте другой сайт"
      ProcedureReturn
    EndIf 
    
    
    If Not getPlayList(@site, @err)
      ResetStructure(@site, site)
      *book\procErr = "не удалось получить плейлист"
      ProcedureReturn 
    EndIf 
    
    ;Tittle
    exp$ = ~"<h1 class=\"b_short-title.*?>(.*?)</h1>"
    *book\name = RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\name = "ErrorTittle"
    EndIf 
    
    ;Authors
    exp$ = ~"itemprop=\"author\">(.*?)</"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
    EndIf 
    
    ;Readers
    exp$ = ~"rel=\"performer\">(.*?)</"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
    EndIf 
    
    ;Description
    exp$ = ~"<div class=\"fullstory\" itemprop=\"description\">(.*?)</div>"
    *book\decription =  RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\decription = "Не удалось загрузить описание: " +  err\error
    EndIf 
    
    ;Image
    exp$ = ~"<meta property=\"og:image\" content=\"(.*?)\""
    *book\coverURL = RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\coverURL = ""
    EndIf
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 76
; FirstLine = 41
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)