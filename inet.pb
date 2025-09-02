DeclareModule GetHTML
  IncludeFile "structures\err.pb"
  
  Declare.s downloadPage(url$, *err.err, referer$="", coockies$="")
EndDeclareModule

Module GetHTML
  Procedure.s downloadPage(url$, *err.err, referer$="", coockies$="") 
    Protected html$, NewMap Header$()
    ; Устанавливаем заголовки запроса
    If referer$
      Header$("referer") = referer$
    EndIf
    
    If coockies$
      Header$("cookie") = coockies$
    EndIf
    
    Header$("User-Agent") = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 Edg/135.0.0.0"
    
    HttpRequest = HTTPRequest(#PB_HTTP_Get, url$, "", 0, Header$())
    If HttpRequest
      If HTTPInfo(HTTPRequest, #PB_HTTP_StatusCode) = "200"
        html$ = HTTPInfo(HTTPRequest, #PB_HTTP_Response)
      Else
        *err\error =  ~"Ошибка выполнения запроса: \n"+url$+~"\n"+HTTPInfo(HTTPRequest, #PB_HTTP_ErrorMessage)
      EndIf 
      FinishHTTP(HttpRequest)
    Else
      *err\error = ~"Ошибка создания запроса: \n"+url$
    EndIf 
    
    
    FreeMap(Header$())
    ProcedureReturn html$
  EndProcedure
EndModule

; Форматирование размера файла
Procedure.s ConvertBytes(bytes)
  Protected result.s
  If bytes >= 1048576
    result = StrF(bytes / 1048576.0, 2) + "mb"
  ElseIf bytes >= 1024
    result = StrF(bytes / 1024.0, 2) + "kb"
  Else
    result = Str(bytes) + "b"
  EndIf
  ProcedureReturn result
EndProcedure

Procedure.s indicateDownProcess(Download, size_file)
  Protected Progress, result$, prevSize, w
  Repeat
      If stop
        AbortHTTP(Download)
      EndIf 
      
      Progress = HTTPProgress(Download)
      Select Progress
        Case #PB_HTTP_Success
          Break
          
        Case #PB_HTTP_Failed
          result$ = "Загрузка не удалась"
          Break
          
        Case #PB_HTTP_Aborted          
          result$ = "Загрузка прервана"
          If w : result$ + "tOut" : EndIf
          Break
          
        Default
          If size_file
            SetGadgetText(#tracker, ConvertBytes(Progress)+ "/" +ConvertBytes(size_file))
            SetGadgetState(#progress_bar, Int(Progress/size_file*100))            
          EndIf 
      EndSelect
      
      If prevSize = Progress
        w+1
      Else
        prevSize = Progress
      EndIf 
      
      If w = 100 : AbortHTTP(Download) : EndIf 
      
      Delay(50)
    ForEver
    
    If size_file
    SetGadgetText(#tracker, ConvertBytes(size_file)+ "/" +ConvertBytes(size_file))
    SetGadgetState(#progress_bar, 0)
  EndIf
    ProcedureReturn result$
EndProcedure

Procedure.s lastHeaders(header$)
  ProcedureReturn StringField(header$, CountString(header$, "HTTP/")+1, "HTTP/")
EndProcedure

; Процедура загрузки файла с отслеживанием прогресса
Procedure.s downFile(url$, name_file$, size_file=0)
  Protected content_length, Download, Progress, result$
  
  If Len(url$) = 0
    ProcedureReturn " пустой URL "
  EndIf 
  
  Download = ReceiveHTTPFile(url$, name_file$, #PB_HTTP_Asynchronous)
  If Download
    result$ = indicateDownProcess(Download, size_file)
    FinishHTTP(Download)
  Else
    result$ = "Ошибка загрузки файла"
  EndIf
  
  ProcedureReturn result$
EndProcedure

Procedure getFileSize(url$, referer$="", cookie$="")
  Protected content_length, HttpRequest, respHeaders$, exp$, err.err, NewMap Header$()
  
  Header$("User-Agent") = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/135.0.0.0 Safari/537.36 Edg/135.0.0.0"
  If referer$
    Header$("referer") = referer$
    Header$("range") = "bytes=0-"
  EndIf
  
  If coockie$
    Header$("cookie") = cookie$
  EndIf
  
  HttpRequest = HTTPRequest(#PB_HTTP_Get, url$, "", #PB_HTTP_HeadersOnly, Header$())
  If HttpRequest    
    
    respHeaders$ = lastHeaders( HTTPInfo(HttpRequest, #PB_HTTP_Headers ))
;     Debug respHeaders$
    If referer$
      exp$ = "[cC]ontent-[rR]ange:.*?/(\d+)"
    Else
      exp$ = "Content-Length:\s*(\d+)"
    EndIf
    
    content_length = Val(RegExp::findOne(respHeaders$, exp$, @err))
    FinishHTTP(HttpRequest)
  EndIf 
  
  ClearStructure(@err, err)
  FreeMap(Header$())
  ProcedureReturn content_length
EndProcedure

Procedure.s downRefererFile(url$, name_file$, size_file=0, referer$="", cookie$="")
  
  If Len(url$) = 0
    ProcedureReturn " пустой URL "
  EndIf 
  
  Protected Download, Progress, result$, *buff, NewMap Header$()
  Header$("referer") = referer$
  If cookie$
    Header$("cookie") = cookie$
  EndIf
  
  
  Download = HTTPRequestMemory(#PB_HTTP_Get, url$, 0, 0, #PB_HTTP_Asynchronous, Header$())
  If Download
    result$ = indicateDownProcess(Download, size_file)
    
    If Len(result$) = 0
      *buff = HTTPMemory(Download)
      
      If CreateFile(0, name_file$) ; Создаём файл
        WriteData(0, *buff, MemorySize(*buff)) ; Записываем данные из буфера
        CloseFile(0)
      Else
        result$ = "Не удалось записать файл на диск"
      EndIf 
      FreeMemory(*buff)
    EndIf 
    FinishHTTP(Download)
    
  Else
    result$ = "Ошибка загрузки файла"
  EndIf
  ProcedureReturn result$
EndProcedure


Procedure.s getCookies()
  Protected json$, err.err
  json$ = GetHTML::downloadPage("https://raw.githubusercontent.com/Band1kut/shared_configs/refs/heads/main/aBook_cookies", @err)
  If err\error
    ProcedureReturn "Не удалось получить coocies: "+err\error
  EndIf 
  
  If ParseJSON(0, json$)
    ExtractJSONMap(JSONValue(0), cookieMap())
    FreeJSON(0)
  Else
    ProcedureReturn "Не удалось спарсить coocies: "+JSONErrorMessage()
  EndIf
EndProcedure

Procedure.s getSupportURL()
  Protected err.err, url$
  url$ = GetHTML::downloadPage("https://raw.githubusercontent.com/Band1kut/shared_configs/refs/heads/main/support_link", @err)
  If err\error Or Len(url$)=0
    ProcedureReturn "https://t.me/GetAudioBook_Support"
  EndIf
  ProcedureReturn url$
EndProcedure


; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 69
; FirstLine = 51
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)