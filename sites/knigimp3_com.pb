DeclareModule Knigimp3_com
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://knigimp3.com/", Knigimp3_com::procPtr)

Module Knigimp3_com
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData  
  
  Procedure.b getPlayList(playListURL$, *err.err, referer$)
    Structure tmp
      title.s
      file.s
    EndStructure
    
    Protected json$, NewList tmpPL.tmp()
    
    json$ = GetHTML::downloadPage(playListURL$, *err.err, referer$)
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
  
  Procedure process(*bookData.bookData)
    
    Protected site.site, err.err, exp$, playListURL$
    *book = *bookData
    
    *book\refererURL = "https://knigimp3.com/"
    
    site\page = GetHTML::downloadPage(*book\url, @err, *book\refererURL, *book\cookie(*book\refererURL))
    If err\error
      ResetStructure(@site, site)
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If FindString(site\page, ">Купить и скачать</a>")
      *book\procErr = ~"Ознакомительный фрагмент :(\nПопробуйте другой сайт"
      ProcedureReturn 
    EndIf
    
    ;Tittle
    exp$ = ~"<li><span>Название:</span>(.*?)</li>"
    *book\name = RegExp::findOne(site\page, exp$, @err)
;     Debug *book\name
    If err\error
      *book\name = "ErrorTittle"
      err\error = ""
    EndIf 
    
    ;Authors
    exp$ = ~"li><span>Автор:</span> <span>(.*?)</li>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
      err\error = ""
    EndIf 
    
    ;Readers
    exp$ = ~"<li><span>Читает:</span>(.*?)</li>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
      err\error = ""
    EndIf 
    
    ;Description
    exp$ = ~"<div class=\"fdesc.*?>(.*?)</div>"
    *book\decription =  RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\decription = "Не удалось загрузить описание: " +  err\error
      err\error = ""
    EndIf 
    
    ;Image
    exp$ = ~"<div class=\"fposter[\\s\\S]*?<img src=\"/(.*?)\""
    *book\coverURL = *book\refererURL+RegExp::findOne(site\page, exp$, @err)
;     Debug *book\coverURL
    If err\error
      *book\coverURL = ""
      err\error = ""
    EndIf
    
    exp$ = "new Playerjs\({.*?(https://.*?\.pl\.txt)"
    playListURL$ = RegExp::findOne(site\page, exp$, @err)
    If err\error  
      ResetStructure(@site, site)
      *book\procErr = "не удалось получить ссылку на плейлист" + err\error
      ProcedureReturn 
    EndIf
    
    If Not getPlayList(playListURL$, @err, *book\refererURL) 
      *book\procErr = "не удалось получить плейлист: " + err\error
      ProcedureReturn 
    EndIf  
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 84
; FirstLine = 65
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)