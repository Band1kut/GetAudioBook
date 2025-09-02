Structure pList
  nameFile.s
  url.s
EndStructure

Structure coockie
  Map coockieMap.s()
EndStructure

Structure bookData
  url.s
  name.s
  authors.s
  readers.s
  coverURL.s
  decription.s
  refererURL.s
  altCoverURL.s
  List playList.pList()
  List altPlayList.plist()
  Map cookie.s()
  procErr.s
EndStructure
; IDE Options = PureBasic 6.20 (Windows - x64)
; CursorPosition = 20
; EnableXP
; DPIAware
; Compiler = PureBasic 6.20 - C Backend (Windows - x64)