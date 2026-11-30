pToken := Gdip_Startup()
; buff characters for stack detection
buff_characters := Map()
buff_characters[0] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAKCAAAAACsrEBcAAAAAnRSTlMAAHaTzTgAAAArSURBVHgBY2Rg+MzAwMALxCAaQoDBZyYYmwlMYmXAAFApWPVnBkYIi5cBAJNvCLCTFAy9AAAAAElFTkSuQmCC")
buff_characters[1] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAIAAAAMCAAAAABt1zOIAAAAAnRSTlMAAHaTzTgAAAACYktHRAD/h4/MvwAAABZJREFUeAFjYPjM+JmBgeEzEwMDLgQAWo0C7U3u8hAAAAAASUVORK5CYII=")
buff_characters[2] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAALCAAAAAB9zHN3AAAAAnRSTlMAAHaTzTgAAABCSURBVHgBATcAyP8BAPMAAADzAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPMAAADzAAAA8wAAAPMAAAAB8wAAAAIAAAAAtc8GqohTl5oAAAAASUVORK5CYII=")
buff_characters[3] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAKCAAAAAC2kKDSAAAAAnRSTlMAAHaTzTgAAAA9SURBVHgBATIAzf8BAPMAAAAAAAAAAAAAAAAAAAAAAAAAAADzAAAAAAAAAAAAAAAAAAAAAPMAAAABAPMAAFILA8/B68+8AAAAAElFTkSuQmCC")
buff_characters[4] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAGCAAAAADBUmCpAAAAAnRSTlMAAHaTzTgAAAApSURBVHgBAR4A4f8AAAAA8wAAAAAAAAAA8wAAAPMAAALzAAAAAfMAAABBtgTDARckPAAAAABJRU5ErkJggg==")
buff_characters[5] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAALCAAAAAB9zHN3AAAAAnRSTlMAAHaTzTgAAABCSURBVHgBATcAyP8B8wAAAAIAAAAAAPMAAAACAAAAAAHzAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHzAAAAgmID1KbRt+YAAAAASUVORK5CYII=")
buff_characters[6] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAJCAAAAAAwBNJ8AAAAAnRSTlMAAHaTzTgAAAA4SURBVHgBAS0A0v8AAAAA8wAAAPMAAADzAAACAAAAAAEA8wAAAPPzAAAA8wAAAAAA8wAAAQAA8wC5oAiQ09KYngAAAABJRU5ErkJggg==")
buff_characters[7] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAMCAAAAABgyUPPAAAAAnRSTlMAAHaTzTgAAABHSURBVHgBATwAw/8B8wAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8wIAAAAAAgAAAABDdgHu70cIeQAAAABJRU5ErkJggg==")
buff_characters[8] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAKCAAAAAC2kKDSAAAAAnRSTlMAAHaTzTgAAAA9SURBVHgBATIAzf8BAADzAAAA8wAAAgAAAAABAPMAAAEAAPMAAADzAAAAAAAAAADzAAAAAADzAAABAADzALv5B59oKTe0AAAAAElFTkSuQmCC")
buff_characters[9] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAQAAAAKCAAAAAC2kKDSAAAAAnRSTlMAAHaTzTgAAAA9SURBVHgBATIAzf8BAADzAAAA8wAAAPMAAAAAAPMAAAEAAPMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA87TcBbXcfy3eAAAAAElFTkSuQmCC")
; bitmaps for buff identification
(bitmaps := Map()).CaseSense := 0
bitmaps["pBMHaste"] := Gdip_CreateBitmap(10,1)
pGraphics := Gdip_GraphicsFromImage(bitmaps["pBMHaste"]), Gdip_GraphicsClear(pGraphics, 0xfff0f0f0), Gdip_DeleteGraphics(pGraphics)
bitmaps["pBMMelody"] := Gdip_CreateBitmap(3,2)
pGraphics := Gdip_GraphicsFromImage(bitmaps["pBMMelody"]), Gdip_GraphicsClear(pGraphics, 0xff242424), Gdip_DeleteGraphics(pGraphics)
bitmaps["pBMHastePlus"] := Gdip_CreateBitmap(20,1)
pGraphics := Gdip_GraphicsFromImage(bitmaps["pBMHastePlus"]), Gdip_GraphicsClear(pGraphics, 0xffeddb4c), Gdip_DeleteGraphics(pGraphics)
bitmaps["pBMOil"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABQAAAABBAMAAAAsvJMWAAAALVBMVEVKRDlNRjlXTTpgVDtwXjhzXzV5ZDaDaziefjutiT3Gm0LWp0XsuEv8xE/+xlCsCySdAAAAFklEQVR4AQELAPT/AO7bl1MQACRorO4cdQTqnFFEXAAAAABJRU5ErkJggg==")
bitmaps["pBMSmoothie"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABgAAAABBAMAAAA2gHOYAAAAMFBMVEVKRDlKRTlYTjpjVjtvXjh1YDV2YTV5YzeNcjmkgzywiz3PokTotUr0vk36w0/+xlDRVtQJAAAAGElEQVR4AQENAPL/AP7JcxAAAAACRWir3x4xBISoIvpcAAAAAElFTkSuQmCC")
bitmaps["pBMBearBrown"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAwAAAABBAMAAAAYxVIKAAAAD1BMVEUwLi1STEihfVWzpZbQvKTt7OCuAAAAEklEQVR4AQEHAPj/ACJDEAE0IgLvAM1oKEJeAAAAAElFTkSuQmCC")
bitmaps["pBMBearBlack"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEUwLi1TTD9lbHNmbXN5enW5oXHQuYJDhTsuAAAAE0lEQVR4AQEIAPf/ACNGUQAVZDIFbwFmjB55HwAAAABJRU5ErkJggg==")
bitmaps["pBMBearPanda"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABAAAAABBAMAAAAlVzNsAAAAGFBMVEUwLi1VU1G9u7m/vLXAvbbPzcXg3dfq6OXkYMPeAAAAFElEQVR4AQEJAPb/AENWchABJ2U0CO4B3TmcTKkAAAAASUVORK5CYII=")
bitmaps["pBMBearPolar"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAElBMVEUwLi1JSUqOlZy0vMbY2dnc3NtuftTJAAAAE0lEQVR4AQEIAPf/AFVDIQASNFUFhQFVdZ1AegAAAABJRU5ErkJggg==")
bitmaps["pBMBearGummy"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEWYprGDrKWisd+hst+ctNtFyJ4xz5uqDngAAAAAE0lEQVR4AQEIAPf/ACNAFWZRBDIFqwFmOuySwwAAAABJRU5ErkJggg==")
bitmaps["pBMBearScience"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEUwLi1TTD+zjUy0jky8l1W5oXHevny+g95vAAAAE0lEQVR4AQEIAPf/ACNGUQAVZDIFbwFmjB55HwAAAABJRU5ErkJggg==")
bitmaps["pBMBearMother"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABAAAAABBAMAAAAlVzNsAAAAJFBMVEVBNRlDNxtTRid8b0avoG69r22+sG7Qw4PRw4Te0Jbk153m2Z5VNHxxAAAAFElEQVR4AQEJAPb/AFVouTECSnZVDPsCv+2QpmwAAAAASUVORK5CYII=")

offsetY := 0

Walk(n, hasteCap:=0)
{
	;hasteCap values > 0 will cause all haste values lower than it to be treated as no haste but haste values above it will be treated as the cap value.
	;In otherwords, no haste compensation up to the cap and then 100% compensation after that.
	static freq := 0, init := DllCall("QueryPerformanceFrequency", "Int64*", &freq) ; obtain frequency on first execution
	
	d := freq // 8, l := n * freq * 4 ; 4 studs in a tile
	
	d += (v := DetectMovespeed(&s, &f, hasteCap)) * (f - s)
	while (d < l)
		d += ((v + 0) + (v := DetectMovespeed(&s, &f, hasteCap)))/2 * (f - s)
}

DetectMovespeed(&s, &f, hasteCap:=0)
{
	static chdc := CreateCompatibleDC(), last_width := 0, _deinit := {}.DefineProp("__Delete", {Call: deinit}), hbm := 0, obm := 0
	DllCall("QueryPerformanceCounter", "Int64*", &s := 0)
	
	global hasty_guard, gifted_hasty, base_movespeed, bitmaps, offsetY
	
	; check roblox window exists
	GetRobloxClientPos()
	if (windowWidth = 0)
		return (DllCall("QueryPerformanceCounter", "Int64*", &f := 0), 10000000) ; large number to break walk loop
	
	; get screen bitmap of buff area from client window
	if (!hbm || last_width != windowWidth) {
		if (hbm)
			SelectObject(chdc, obm), DeleteObject(hbm)
		
		hbm := CreateDIBSection(windowWidth, 30, chdc), obm := SelectObject(chdc, hbm)
		last_width := windowWidth
	}
	hhdc := GetDC()
	BitBlt(chdc, 0, 0, windowWidth, 30, hhdc, windowX, windowY+offsetY+48)
	ReleaseDC(hhdc)
	pBMArea := Gdip_CreateBitmapFromHBITMAP(hbm)
	
	; find haste buffs (haste, coconut haste)
	x := 0
	haste := 0 ; initially haste is number of hastes found (since haste = coconut haste icon)
	Loop 3 ; melody, haste, coconut haste
	{
		if (Gdip_ImageSearch(pBMArea, bitmaps["pBMHaste"], &list, x, 14, , , , , 6) != 1)
			break ; no possibility of haste
		
		x := SubStr(list, 1, InStr(list, ",")-1), y := SubStr(list, InStr(list, ",")+1)
		
		if (Gdip_ImageSearch(pBMArea, bitmaps["pBMMelody"], , x+2, , x+Max(16, 2*y-24), y, 12) = 0)
		{
			haste++ ; not melody, so haste
			if (haste = 1)
				x1 := x, y1 := y ; normal haste is always leftmost image
		}
		
		x += 2*y-14 ; skip this buff on next search
	}
	
	; analyse haste stacks (haste: 0=none, 1=haste, 2=haste+coconut)
	coconut_haste := (haste = 2) ? 1 : 0
	if haste
		haste := HasteStack(pBMArea, x1, y1) ; use User 3 icon-relative count region
	else
		HasteStack(0, 0, 0, 1) ; clear cached stacks when the Haste icon disappears
	
	; find other movespeed affecting buffs (haste+, bear, oil, super smoothie)
	haste_plus := (Gdip_ImageSearch(pBMArea, bitmaps["pBMHastePlus"], , , 25, , 27, , , 2) = 1) ; SearchDirection 2 is faster for on/off
	oil := (Gdip_ImageSearch(pBMArea, bitmaps["pBMOil"], , , 25, , 27, 4, , 2) = 1)
	smoothie := (Gdip_ImageSearch(pBMArea, bitmaps["pBMSmoothie"], , , 25, , 27, 4, , 2) = 1)
	bear := 0
	for v in ["Brown","Black","Panda","Polar","Gummy","Science","Mother"]
	{
		if (Gdip_ImageSearch(pBMArea, bitmaps["pBMBear" v], , , 25, , 27, 8, , 2) = 1)
		{
			bear := 1
			break
		}
	}
	Gdip_DisposeImage(pBMArea)
	
	; use movespeed formula on obtained values
	v := ((base_movespeed + (coconut_haste ? 10 : 0) + (bear ? 4 : 0)) * (hasty_guard ? 1.1 : 1) * (gifted_hasty ? 1.15 : 1) * (1 + max(0, haste-hasteCap)*0.1) * (haste_plus ? 2 : 1) * (oil ? 1.2 : 1) * (smoothie ? 1.25 : 1))
	
	return (DllCall("QueryPerformanceCounter", "Int64*", &f := 0), v)
	deinit(*) {
		if (hbm && obm)
			SelectObject(chdc, obm)

		if (hbm)
			DeleteObject(hbm)

		if (chdc)
			DeleteDC(chdc)
	}
}

; Use User 3's icon-relative count region in the existing buff-strip capture, with User 6's current-font reader.
HasteStack(pBMArea, hasteX, hasteY, reset := 0)
{
	global buff_characters
	static lastStack := 1, lastTick := 0, lastGood := 0, lastX := -100, lastY := -100, lastDump := 0, lastReadKnown := 0
	if reset
	{
		lastStack := 1, lastTick := 0, lastGood := 0, lastX := -100, lastY := -100, lastReadKnown := 0
		HasteStack_ReportToStatMonitor(0)
		return 1
	}
	if ((A_TickCount - lastTick < 1000) && (Abs(hasteX - lastX) <= 6) && (Abs(hasteY - lastY) <= 3))
	{
		HasteStack_ReportToStatMonitor(lastReadKnown ? lastStack : -1)
		return lastStack
	}
	lastTick := A_TickCount, lastX := hasteX, lastY := hasteY

	numberX1 := hasteX+2*hasteY-44, numberY1 := Max(0, hasteY-18)
	numberX2 := hasteX+2*hasteY-14, numberY2 := hasteY-1
	n := "", digitMatch := "", digitPattern := "", ocrHaste := "", x10Match := 0
	Loop 9
	{
		if (Gdip_ImageSearch(pBMArea, buff_characters[10-A_Index], , numberX1, numberY1, numberX2, numberY2) = 1)
		{
			digitPattern := 10-A_Index
			n := (A_Index = 9) ? 10 : 10 - A_Index
			digitMatch := n
			break
		}
	}
	if (n = "") && ((ocrHaste := nm_OCRReadStack(pBMArea, numberX1, numberY1, numberX2, numberY2, 10, 0)) != "")
		n := ocrHaste
	x10Match := nm_OCR_HasX10(pBMArea, numberX1, numberY1, numberX2, numberY2)
	if x10Match
		n := 10

	; Save the exact source crop and OCR result on an x1/no-match, at most every 30 seconds.
	if (n = "") && (A_TickCount - lastDump > 30000)
	{
		lastDump := A_TickCount
		debugX := Max(0, hasteX - 12), debugW := Min(72, Gdip_GetImageWidth(pBMArea) - debugX)
		debugH := Gdip_GetImageHeight(pBMArea)
		if (debugW > 0 && debugH > 0)
		{
			pDebug := Gdip_CloneBitmapArea(pBMArea, debugX, 0, debugW, debugH)
			debugResult := nm_OCR_FromBitmap(pDebug, 3, 0)
			nm_OCR_SaveDebug(pDebug, debugResult, "haste_fail")
			try FileOpen(nm_OCR_RootDir() "\tools\OCR_debug\haste_fail.txt", "a").Write("Haste icon x: " hasteX ", number area x" numberX1 "-" numberX2 " y" numberY1 "-" numberY2 "; source strip starts at x" debugX Chr(10))
			Gdip_DisposeImage(pDebug)
		}
	}
	if (n != "") {
		lastStack := n, lastGood := A_TickCount, lastReadKnown := 1
	} else {
		lastReadKnown := 0
		if (A_TickCount - lastGood > 20000)
			lastStack := 1 ; Movement fallback: x1 has no visible count after a full Haste duration without a read.
	}

	try {
		logPath := nm_OCR_RootDir() "\tools\OCR_debug\haste_log.txt"
		DirCreate nm_OCR_RootDir() "\tools\OCR_debug"
		if (FileExist(logPath) && FileGetSize(logPath) > 50000)
			FileDelete logPath
		logRead := (n != "") ? "x" n : "unknown"
		logDigit := (digitMatch != "") ? ("x" digitMatch ((digitPattern = 1) ? " from leading glyph 1" : "")) : "none"
		logSource := x10Match ? "x10 helper" : (digitMatch != "") ? ((digitPattern = 1) ? "leading-one digit template" : "digit template") : (ocrHaste != "") ? "OCR" : "none"
		logOCR := (ocrHaste != "") ? "x" ocrHaste : "none"
		fallback := (n = "") ? ("unknown; movement estimate x" lastStack) : "measured"
		FileAppend FormatTime(, "HH:mm:ss") "  haste icon x" hasteX "  read: " logRead "  (source: " logSource ", digit template: " logDigit ", OCR: " logOCR ", x10 helper: " (x10Match ? "matched" : "no match") ", fallback: " fallback ", count area x" numberX1 "-" numberX2 " y" numberY1 "-" numberY2 ")" Chr(10), logPath
	}
	; Keep movement on the last usable estimate, but record a failed visual read as unknown in the hourly report.
	HasteStack_ReportToStatMonitor(lastReadKnown ? lastStack : -1)
	return lastStack
}

; Share the movement reader's measured Haste value with StatMonitor; -1 means the visible count was unreadable.
; Send once per six-second report slot, and again if the reading changes within that slot.
HasteStack_ReportToStatMonitor(value)
{
	static lastSlot := -1, lastValue := -1, lastHwnd := 0
	static lastSampleHour := "", lastSampleSlot := -1, lastSampleValue := -1
	timeValue := (60*A_Min+A_Sec)//6
	slot := (timeValue = 0) ? 600 : timeValue
	hourKey := FormatTime(, "yyyyMMddHH")
	sampleDir := nm_OCR_RootDir() "\settings"
	samplePath := sampleDir "\movement_haste_" hourKey ".csv"
	newSampleHour := (lastSampleHour != hourKey)
	; Persist the reader's value by hourly graph slot so StatMonitor can recover samples even if its
	; asynchronous window message is missed or arrives while it is sampling the same slot.
	try {
		DirCreate sampleDir
		if newSampleHour {
			previousHour := FormatTime(DateAdd(A_Now, -1, "Hours"), "yyyyMMddHH")
			Loop Files sampleDir "\movement_haste_*.csv"
			{
				fileHour := RegExReplace(A_LoopFileName, "^movement_haste_(\d{10})\.csv$", "$1")
				if (fileHour != hourKey && fileHour != previousHour)
					try FileDelete A_LoopFileFullPath
			}
			lastSampleHour := hourKey
		}
		if (newSampleHour || (slot != lastSampleSlot) || (value != lastSampleValue)) {
			FileAppend slot "," value "`n", samplePath, "UTF-8"
			lastSampleSlot := slot, lastSampleValue := value
		}
	}
	catch {
		; Keep the existing message route available if writing the shared sample file fails.
	}
	; StatMonitor may have a hidden main window, so include hidden windows in the lookup.
	oldDetectHidden := A_DetectHiddenWindows
	DetectHiddenWindows true
	hwnd := WinExist("StatMonitor.ahk ahk_class AutoHotkey")
	DetectHiddenWindows oldDetectHidden
	if !hwnd
		return 0
	if ((slot = lastSlot) && (value = lastValue) && (hwnd = lastHwnd))
		return 0
	try PostMessage 0x5556, 2, value, , "ahk_id " hwnd
	catch
		return 0
	lastSlot := slot, lastValue := value, lastHwnd := hwnd
	return 1
}
