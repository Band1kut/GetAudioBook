DeclareModule Knizhin_net
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://knizhin.net/", Knizhin_net::procPtr)

Module Knizhin_net
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData  
  
  Procedure.b getPlayList(playListURL$, *err.err)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected json$, NewList tmpPL.tmp()
    
    json$ = GetHTML::downloadPage(playListURL$, *err.err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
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
  
  Procedure.s getBookID(coverURL$, *err.err)
    Protected exp$, id$
    exp$ = "/(\d+)_cover"
    id$ = RegExp::findOne(coverURL$, exp$, *err)
    ProcedureReturn id$
  EndProcedure  
  
  Procedure process(*bookData.bookData)
    
    Protected site.site, err.err, exp$
    *book = *bookData
    
    *book\refererURL = "https://knizhin.net/"
    
    site\page = GetHTML::downloadPage(*book\url, @err)
    If err\error
      ResetStructure(@site, site)
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If FindString(site\page, "ознакомительный фрагмент")
      *book\procErr = ~"Ознакомительный фрагмент :(\nПопробуйте другой сайт"
      ProcedureReturn 
    EndIf
    
    ;Tittle
    exp$ = ~"<h1 class=\"text-break\">(.*?)</h1>"
    *book\name = RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\name = "ErrorTittle"
      err\error = ""
    EndIf 
    
    ;Authors
    exp$ = "Автор:\s+(.*?)</h6>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
      err\error = ""
    EndIf 
    
    ;Readers
    exp$ = "Читает:\s+(.*?)</h6>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
      err\error = ""
    EndIf 
    
    ;Description
    exp$ = ~"<div class=\"description\">(.*?)</div>"
    *book\decription =  RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\decription = "Не удалось загрузить описание: " +  err\error
      err\error = ""
    EndIf 
    
    ;Image
    exp$ = ~"<meta property=\"og:image\" content=\"(.*?)\""
    *book\coverURL = RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\coverURL = ""
      err\error = ""
    EndIf
    
    bookID$ = getBookID(*book\coverURL, @err)
    If err\error Or Len(bookID$) = 0
      *book\procErr = "Не удалось загрузить плейлист"
      ResetStructure(@site, site)
      ProcedureReturn 
    EndIf
    
    If Not getPlayList(*book\refererURL+"wp-content/uploads/playlist/"+bookID$+".txt", @err) 
      *book\procErr = "не удалось получить плейлист" + err\error
    EndIf 
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 95
; FirstLine = 65
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)