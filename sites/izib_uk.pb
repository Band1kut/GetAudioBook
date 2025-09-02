DeclareModule Izib_uk
  IncludeFile "..\structures\err.pb"
  IncludeFile "..\structures\bookData.pb"
  Declare process(*bookData.bookData)
  procPtr = @process()
EndDeclareModule

addToBCmap("https://izib.uk/", Izib_uk::procPtr)

Module Izib_uk
  Structure site
    page.s
  EndStructure
  
  Global *book.bookData  
  
  Procedure.b getPlayList(*site.site, exp$, *err.err)
    
    Protected json$, pref$, tracks
    
    json$ = RegExp::findOne(*site\page, exp$, @err)
    If *err\error
      ProcedureReturn #False
    EndIf 
    
    If ParseJSON(0, json$)
      
      pref$ = "https://"+GetJSONString(GetJSONMember(JSONValue(0), "mp3_url_prefix"))+"/"
      tracks = GetJSONMember(JSONValue(0), "tracks")
      
      
      For i = 0 To JSONArraySize(tracks) - 1
        AddElement(*book\playList())
        *book\playList()\nameFile = GetJSONString(GetJSONElement(GetJSONElement(tracks, i), 1))
        *book\playList()\url = pref$+GetJSONString(GetJSONElement(GetJSONElement(tracks, i), 4))
      Next
      FreeJSON(0)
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
    
;     *book\refererURL = "https://lis10book.com/"
    
    site\page = GetHTML::downloadPage(*book\url, @err)
    If err\error
      ResetStructure(@site, site)
      *book\procErr = "не удалось загрузить страницу, проверьте ссылку"
      ProcedureReturn 
    EndIf 
    
    If FindString(site\page, ">Фрагмент</span>")
      *book\procErr = ~"Ознакомительный фрагмент :(\nПопробуйте другой сайт"
      ProcedureReturn 
    EndIf
    
    ;Tittle
    exp$ = ~"itemprop=\"name\">(.*?)</span>"
    *book\name = RegExp::findOne(site\page, exp$, @err)
    If err\error
      *book\name = "ErrorTittle"
      err\error = ""
    EndIf 
    
    ;Authors
    exp$ =  ~"<a href=\"/author\\d+\">(.*?)</a>"
    *book\authors = getAutors(@site, exp$, @err)
    If err\error
      *book\authors = "ErrorAuthorName"
      err\error = ""
    EndIf 
    
    ;Readers
    exp$ = ~"<a href=\"/reader\\d+\">(.*?)</a>"
    *book\readers = getAutors(@site, exp$, @err)
    If err\error
      *book\readers = "ErrorReaderName"
      err\error = ""
    EndIf 
    
    ;Description
    exp$ = ~"itemprop=\"description\">(.*?)</div>"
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
    
    exp$ = "new XSPlayer\((.*?)\);"
    If Not getPlayList(@site, exp$, @err) 
      *book\procErr = "не удалось получить плейлист" + err\error
    EndIf 
    
    ResetStructure(@site, site)
  EndProcedure
EndModule

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 75
; FirstLine = 52
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)