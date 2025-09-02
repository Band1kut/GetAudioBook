DeclareModule RegExp
  IncludeFile "structures\err.pb"
  Declare.s findOne(text$, exp$, *err.err)
  Declare.s findMany(text$, exp$, List resultList.s(), *err.err)
  Declare.s mergeStrings(List listStrings.s(), sep$=", ")
EndDeclareModule

Module RegExp
  Procedure.s findOne(text$, exp$, *err.err)
    Protected result$, re
    
    ; Создаем регулярное выражение
    re = CreateRegularExpression(#PB_Any, exp$, #PB_RegularExpression_DotAll)
    If re
      If ExamineRegularExpression(re, text$)
        NextRegularExpressionMatch(re)
        result$ = RegularExpressionGroup(re, 1)  ; Извлекаем первую группу
      Else
        *err\error = "Ошибка регулярного выражения:" + RegularExpressionError()
      EndIf
    Else
      *err\error = "Ошибка регулярного выражения:" + RegularExpressionError()
    EndIf
    
    FreeRegularExpression(re)
    ProcedureReturn result$
  EndProcedure
  
  Procedure.s findMany(text$, exp$, List resultList.s(), *err.err)
    Protected re = CreateRegularExpression(#PB_Any, exp$, #PB_RegularExpression_DotAll)
    If re
      If ExamineRegularExpression(re, text$)
        While NextRegularExpressionMatch(re)
          AddElement(resultList())
          resultList() = RegularExpressionGroup(re, 1)
        Wend 
      Else
        *err\error = "Ошибка регулярного выражения:" + RegularExpressionError()
      EndIf
    Else
      *err\error = "Ошибка регулярного выражения:" + RegularExpressionError()
    EndIf
  EndProcedure
  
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
EndModule


; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 29
; Folding = -
; EnableXP
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)