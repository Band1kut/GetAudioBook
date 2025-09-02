; Удаление файлов по расширению
Procedure delFilesByExt(path$, ext$)
  If ExamineDirectory(0, path$, ext$)
    While NextDirectoryEntry(0)
      If DirectoryEntryType(0) = #PB_DirectoryEntry_File
        file$ = path$ + DirectoryEntryName(0)
        If Not DeleteFile(file$)
          RenameFile(file$, file$+".delete")
        EndIf
      EndIf
    Wend
    FinishDirectory(0)
  Else
    MessageRequester("Ошибка", "Не удалось открыть папку: " + directory$)
  EndIf
EndProcedure

; Проверка существования файла
Procedure.b fileExists(path$, name_file$, size_file=0)
  Protected result.b
  If ExamineDirectory(0, path$, name_file$)
    If NextDirectoryEntry(0)
      If Not size_file
        result = #True
      ElseIf DirectoryEntryType(0) = #PB_DirectoryEntry_File  
        If size_file = DirectoryEntrySize(0)
          result = #True
        EndIf
      EndIf
    EndIf 
    FinishDirectory(0)
  Else
    MessageRequester("Ошибка", "Не удалось открыть папку: " + directory$)
  EndIf
  ProcedureReturn result
EndProcedure

; Создание полного пути с проверкой и созданием директорий
Procedure.s CreateFullPath(path$)
  Protected Parts$, i, CurrentPath$
  
  ; Нормализуем путь
  If Right(path$, 1) = "\" Or Right(path$, 1) = "/"
    path$ = Left(path$, Len(path$) - 1)
  EndIf
  
  path$ = ReplaceString(path$, "/", "\")
  
  ; Постепенно создаем все поддиректории
  Parts$ = StringField(path$, 1, "\")
  CurrentPath$ = Parts$
  
  For i = 2 To CountString(path$, "\") + 1
    Parts$ = StringField(path$, i, "\")
    CurrentPath$ + "\" + Parts$
    If FileSize(CurrentPath$) <> -2
      CreateDirectory(CurrentPath$)
    EndIf
  Next
  
  ProcedureReturn path$ + "\"  
EndProcedure

Procedure.s SanitizePath(path$)
  ; Список небезопасных символов в путях Windows
  Protected forbiddenChars$ = "\/:*!?<>|" + Chr(34) ; + кавычки
  Protected i, char$, safePath$
  
  ; Проверяем каждый символ в пути
  For i = 1 To Len(path$)
    char$ = Mid(path$, i, 1)
    
    ; Заменяем небезопасные символы на подчеркивание
    If FindString(forbiddenChars$, char$)
      safePath$ + "_"
    Else
      safePath$ + char$
    EndIf
  Next
  
  ; Удаляем ведущие и завершающие пробелы и точки (особенно важно для Windows)
  safePath$ = Trim(safePath$)
  While Right(safePath$, 1) = "."
    safePath$ = Left(safePath$, Len(safePath$) - 1)
  Wend
  
  ; Проверяем зарезервированные имена устройств Windows
  Protected fileName$ = GetFilePart(safePath$)
  Select UCase(fileName$)
    Case "CON", "PRN", "AUX", "NUL", 
         "COM1", "COM2", "COM3", "COM4", "COM5", "COM6", "COM7", "COM8", "COM9",
         "LPT1", "LPT2", "LPT3", "LPT4", "LPT5", "LPT6", "LPT7", "LPT8", "LPT9"
      safePath$ + "_" ; Добавляем подчеркивание к зарезервированным именам
  EndSelect
  
  ProcedureReturn safePath$
EndProcedure

; Подготовка директории для сохранения
Procedure.s prepareDir(bookName$)
  Protected path$
  
  path$ = GetGadgetText(#npt_path)
  If Right(path$, 1) <> "\"
    path$ + "\"
  EndIf 
  
  path$ + SanitizePath(bookName$) + "\"
  
  ProcedureReturn CreateFullPath(path$)
EndProcedure

; Обработчик кнопки выбора пути
Procedure path_button()
  Protected defaultPath$, path$
  defaultPath$ = GetEnvironmentVariable("USERPROFILE") + "\Music\"  
  path$ = PathRequester("Выберите папку для схранения", defaultPath$)
  
  If path$ 
    SetGadgetText(#npt_path, path$)
    ProcedureReturn
  EndIf
  
  If Len(GetGadgetText(#npt_path)) = 0
    MessageRequester("Предупреждение", "Путь сохранения не может быть пустым", #PB_MessageRequester_Warning)
  EndIf 
EndProcedure

; Процедура обновления файла описания
Procedure updateDecription(path$, text$)
  If OpenFile(0, path$)
    FileSeek(0, Lof(0))  ; Перемещаемся в конец файла
    WriteStringN(0, text$)
    CloseFile(0)
  EndIf
EndProcedure
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 135
; FirstLine = 85
; Folding = --
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)