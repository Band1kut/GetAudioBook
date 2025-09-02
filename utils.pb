DeclareModule Utils
  Declare.s mergeStrings(List listStrings.s(), sep$=", ")
  Declare.s strDecode(str.s)
EndDeclareModule

Module Utils
  Procedure.s mergeStrings(List listStrings.s(), sep$=", ")
    Protected resultString$, first.b = #True
    ForEach listStrings()
      If first
        resultString$ = listStrings()
        first = #False
      Else
        resultString$ +sep$+ listStrings()
      EndIf
    Next
    ProcedureReturn resultString$
  EndProcedure
  
  Procedure.s strDecode(str.s)
    Protected chars.s = "PUhncLHApBrM7GvdqT4tNWRjemgak9oVzwZ8K1XDfY5bQOSlsF26yi0JCIuxE3+/="
    Protected standardChars.s = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="
    Protected converted.s = ""
    Protected i.i
    
    ; Конвертируем кастомный base64 в стандартный
    For i = 1 To Len(str)
      Protected pos.i = FindString(chars, Mid(str, i, 1), 1)
      If pos > 0
        converted + Mid(standardChars, pos, 1)
      EndIf
    Next
    
    ; Декодируем стандартный base64
    Protected *buffer = AllocateMemory(Len(converted) * 2)
    Protected size.i = Base64Decoder(converted, *buffer, MemorySize(*buffer))
    
    If size > 0
      ProcedureReturn PeekS(*buffer, -1, #PB_UTF8)
    Else
      ProcedureReturn ""
    EndIf
    
    FreeMemory(*buffer)
  EndProcedure
EndModule


; Функция для декодирования всех HTML-сущностей
Procedure.s DecodeHtmlEntities(input$)
  Protected count, match$, replacement$, code.l, output$ = input$
  ; Словарь известных сущностей (включая числовые и именованные)
  Static NewMap entities.s()
  
  If Not MapSize(entities())
    entities("&#8220;") = Chr(34)   ; " (левая двойная кавычка)
    entities("&#8221;") = Chr(34)   ; " (правая двойная кавычка)
    entities("&#8216;") = Chr(39)   ; ' (левая одинарная кавычка)
    entities("&#8217;") = Chr(39)   ; ' (правая одинарная кавычка)
    entities("&#8211;") = Chr(8211) ; – (короткое тире)
    entities("&#8212;") = Chr(8212) ; — (длинное тире)
    entities("&#x201C;") = Chr(34)  ; " (шестнадцатеричная, левая двойная кавычка)
    entities("&#x201D;") = Chr(34)  ; " (шестнадцатеричная, правая двойная кавычка)
    entities("&#x2018;") = Chr(39)  ; ' (шестнадцатеричная, левая одинарная кавычка)
    entities("&#x2019;") = Chr(39)  ; ' (шестнадцатеричная, правая одинарная кавычка)
    entities("&#x2013;") = Chr(8211); – (шестнадцатеричная, короткое тире)
    entities("&#x2014;") = Chr(8212); — (шестнадцатеричная, длинное тире)
    entities("&quot;") = Chr(34)    ; " (двойная кавычка)
    entities("&amp;") = "&"         ; &
    entities("&lt;") = "<"          ; <
    entities("&gt;") = ">"          ; >
    entities("&nbsp;") = Chr(160)   ; Неразрывный пробел
    entities("&#39;") = "'"         ; '
    entities("&apos;") = "'"        ; '
    entities("&copy;") = Chr(169)   ; ©
    entities("&reg;") = Chr(174)    ; ®
    entities("&euro;") = Chr(8364)  ; €
  EndIf 
  
  
  ; Заменяем числовые и именованные сущности
  If CreateRegularExpression(0, "&#([0-9]+);|&#x([0-9a-fA-F]+);|&[a-zA-Z]+;")
    count = ExamineRegularExpression(0, output$)
    While NextRegularExpressionMatch(0)
      match$ = RegularExpressionMatchString(0)
      
      ; Проверяем, есть ли сущность в словаре
      If FindMapElement(entities(), match$)
        replacement$ = entities()
      Else
        code.l
        If RegularExpressionGroup(0, 1) ; Десятичная сущность
          code = Val(RegularExpressionGroup(0, 1))
        ElseIf RegularExpressionGroup(0, 2) ; Шестнадцатеричная сущность
          code = Val("$" + RegularExpressionGroup(0, 2))
        EndIf
        If code >= 32 And code <= 65535 ; Ограничиваем диапазон для безопасности
          replacement$ = Chr(code)
        Else
          replacement$ = match$ ; Если код вне диапазона, оставляем сущность без изменений
        EndIf
      EndIf
      output$ = ReplaceString(output$, match$, replacement$)
    Wend
    FreeRegularExpression(0)
  EndIf
  
  ProcedureReturn output$
EndProcedure

Procedure yaSearch(query$)
  Static sitesList$
  If  Len(sitesList$) = 0
    Protected first = #True
    
    ForEach bcMap()
      If first
        sitesList$ = " site:"+StringField( MapKey(bcMap()), 3, "/")
        first = #False
        Continue
      EndIf
      sitesList$ + " | site:"+StringField( MapKey(bcMap()), 3, "/")
    Next
    
  EndIf
  
  If Len(query$)
    RunProgram("https://ya.ru/search/?text="+URLEncoder(query$+sitesList$))
  EndIf
EndProcedure

Procedure addToBCmap(host_pref$, procPtr)
  AddMapElement(bcMap(), host_pref$)
  bcMap()\procPtr = procPtr
EndProcedure

Procedure getProcPtr(host_pref$)
  Protected c = FindString(host_pref$, "/", 9)
  
  If Not c : ProcedureReturn : EndIf 
  
  If FindMapElement(bcMap(), Mid(host_pref$, 1, c))
    ProcedureReturn bcMap()\procPtr
  EndIf 
EndProcedure

Procedure visualParse(semaphore)
  Protected s, ms
  Repeat
    If TrySemaphore(semaphore) : Break : EndIf
    If ms > 9
      ms = 0
      s +1
    EndIf 
    
    Delay(100)
    SetGadgetText(#src_info, "Получение данных... "+Str(s)+"."+Str(ms))
    ms+1
  ForEver
  
EndProcedure

; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 157
; FirstLine = 121
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)