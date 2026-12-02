/*
Natro Macro (https://github.com/NatroTeam/NatroMacro)
Copyright © Natro Team (https://github.com/NatroTeam)

This file is part of Natro Macro. Our source code will always be open and available.

Natro Macro is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

Natro Macro is distributed in the hope that it will be useful. This does not give you the right to steal sections from our code, distribute it under your own name, then slander the macro.

You should have received a copy of the license along with Natro Macro. If not, please redownload from an official source.
*/

;//todo: Lots of inefficient code here. Switch to PostMessages instead of writing to nm_config and general rewrites
#SingleInstance Force
#NoTrayIcon
#MaxThreads 255

#Include "%A_ScriptDir%\..\lib"
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "Roblox.ahk"
#Include "DurationFromSeconds.ahk"
#Include "nowUnix.ahk"
#include "ErrorHandling.ahk"
SetWorkingDir A_ScriptDir "\.."

if (A_Args.Length = 0)
{
	msgbox "This script needs to be run by Natro Macro! You are not supposed to run it manually."
	ExitApp
}

;initialization
resetTime:=LastState:=LastConvertBalloon:=nowUnix()
state:=0
MacroState:=2
;NightLastDetected := A_Args[1] not in use
;VBLastKilled := A_Args[2] not in use
StingerCheck := A_Args[3]
;StingerDailyBonusCheck := A_Args[4] not in use
AnnounceGuidingStar := A_Args[5]
ReconnectInterval := A_Args[6]
ReconnectHour := A_Args[7]
ReconnectMin := A_Args[8]
EmergencyBalloonPingCheck := A_Args[9]
ConvertBalloon := A_Args[10]
NightMemoryMatchCheck := A_Args[11]
; natro_macro passes this as the 13th argument (the 12th is a spare "0"), so night announcements must be read from 13
NightAnnouncementCheck := A_Args.Has(13) ? A_Args[13] : (A_Args.Has(12) ? A_Args[12] : 0)

pToken := Gdip_Startup()
bitmaps := Map(), bitmaps.CaseSense := 0
#Include "%A_ScriptDir%\..\nm_image_assets\offset\bitmaps.ahk"
#Include "%A_ScriptDir%\..\nm_image_assets\night\bitmaps.ahk"

CoordMode "Pixel", "Screen"
DetectHiddenWindows 1

;OnMessages
OnExit((*) => ProcessClose(DllCall("GetCurrentProcessId")))
OnMessage(0x5552, nm_setGlobalInt, 255)
OnMessage(0x5553, nm_setGlobalStr, 255)
OnMessage(0x5554, nm_setGlobalNum, 255)
OnMessage(0x5555, nm_setState, 255)
OnMessage(0x5556, nm_sendHeartbeat)

loop {
	hwnd := GetRobloxHWND(), GetRobloxClientPos(hwnd), offsetY := GetYOffset(hwnd)
	nm_deathCheck()
	nm_guidCheck()
	nm_popStarCheck()
	nm_CheckNight()
	nm_backpackPercentFilter()
	nm_guidingStarDetect()
	nm_dailyReconnect()
	nm_EmergencyBalloon()
	sleep 1000
}

nm_setGlobalNum(wParam, lParam, *){
	Critical
	global resetTime, StingerCheck, LastConvertBalloon, NightMemoryMatchCheck, NightAnnouncementCheck
	static arr:=["resetTime", 0, 0, "StingerCheck", 0, "LastConvertBalloon", "NightMemoryMatchCheck", 0, "NightAnnouncementCheck"]

	try var := arr[wParam], %var% := lParam
	return 0
}

nm_setState(wParam, lParam, *){
	Critical
	global state, lastState
	state := wParam, LastState := lParam
	return 0
}

nm_deathCheck(){
	global resetTime, windowX, windowY, windowWidth, windowHeight
	static LastDeathDetected:=0, LastDeathOCRCheck:=0
	if (((nowUnix()-resetTime)<=20) || ((nowUnix()-LastDeathDetected)<=10) || ((nowUnix()-LastDeathOCRCheck)<2))
		return
	LastDeathOCRCheck := nowUnix()
	pBMDeath := 0
	try {
		; The current Roblox death toast is in the lower-right corner. OCR the toast text
		; instead of matching a font-dependent bitmap.
		ocrW := Min(500, windowWidth//2), ocrH := Min(130, windowHeight//3)
		pBMDeath := Gdip_BitmapFromScreen((windowX+windowWidth-ocrW) "|" (windowY+windowHeight-ocrH) "|" ocrW "|" ocrH)
		if !pBMDeath
			return
		ocrResult := nm_OCR_FromBitmap(pBMDeath, 2)
		Gdip_DisposeImage(pBMDeath)
		if !ocrResult
			return
		deathText := nm_OCR_Norm(ocrResult.Text)
		if !(InStr(deathText, "recoveratthehive") || InStr(deathText, "beesmustrecoveratthehive"))
			return
	} catch {
		if pBMDeath {
			try {
				Gdip_DisposeImage(pBMDeath)
			} catch {
			}
		}
		return
	}
	if WinExist("natro_macro ahk_class AutoHotkey") {
		PostMessage 0x5555, 1, 1
		Send_WM_COPYDATA("You Died", "natro_macro ahk_class AutoHotkey")
	}
	LastDeathDetected := nowUnix()
}

nm_guidCheck(){
	global windowX, windowY, windowWidth, windowHeight, offsetY, state
	static LastFieldGuidDetected:=1, FieldGuidDetected:=0, confirm:=0
	try
		result := ImageSearch(&FoundX, &FoundY, windowX, windowY+offsetY+30, windowX+windowWidth, windowY+offsetY+90, "*50 nm_image_assets\boostguidingstar.png")
	catch
		return
	if (result = 1) { ;Guid Detected
		confirm:=0
		if ((FieldGuidDetected = 0) && (state = 1)) {
			FieldGuidDetected := 1
			if WinExist("natro_macro ahk_class AutoHotkey") {
				PostMessage 0x5555, 6, 1
				Send_WM_COPYDATA("Detected: Guiding Star Active", "natro_macro ahk_class AutoHotkey")
			}
			LastFieldGuidDetected := nowUnix()
		}
	}
	else if ((nowUnix() - LastFieldGuidDetected > 5) && FieldGuidDetected){
		confirm++
		if (confirm >= 5) {
			confirm:=0
			FieldGuidDetected := 0
			if WinExist("natro_macro ahk_class AutoHotkey") {
				PostMessage 0x5555, 6, 0
			}
		}
	}
}

nm_popStarCheck(){
	static HasPopStar:=0, PopStarActive:=0
	try
		result := ImageSearch(&FoundX, &FoundY, windowX + windowWidth//2 - 275, windowY + 3*windowHeight//4, windowX + windowWidth//2 + 275, windowY + windowHeight, "*30 nm_image_assets\popstar_counter.png")
	catch
		return
	if (result = 1) { ;Has Pop
		if (HasPopStar = 0){
			HasPopStar := 1
			if WinExist("natro_macro ahk_class AutoHotkey") {
				PostMessage 0x5555, 7, 1
			}
		}
		if (HasPopStar && (PopStarActive = 1)){
			PopStarActive := 0
			if WinExist("natro_macro ahk_class AutoHotkey") {
				PostMessage 0x5555, 8, 0
			}
			if WinExist("StatMonitor.ahk ahk_class AutoHotkey") {
				PostMessage 0x5556, 1, 0
			}
		}
	} else {
		if (HasPopStar && (PopStarActive = 0) && (state = 1)){
			PopStarActive := 1
			if WinExist("natro_macro ahk_class AutoHotkey") {
				PostMessage 0x5555, 8, 1
				;Send_WM_COPYDATA("Detected: Pop Star Active", "natro_macro ahk_class AutoHotkey")
			}
			if WinExist("StatMonitor.ahk ahk_class AutoHotkey") {
				PostMessage 0x5556, 1, 1
			}
		}
	}
}

nm_CheckNight() {
	global NightAnnouncementCheck
	static nightConfidence := 0, NightLastDetected := 0, LastNightState := 0
	; timing diagnostics: when the scene last looked like day, when it first looked dim, and when night was announced
	static lastBrightTime := 0, firstDimTime := 0, detectedAt := 0, brightRun := 0
	; 0 = day, 1 = night, 2 = dusk
	night := 0

	; Read the night announcement setting straight from the config every 30 s instead of trusting the launch
	; argument alone, so a missed/changed argument can never leave night detection silently off.
	static lastCfgRead := 0, startLogged := 0, lastIdleLog := 0
	if (nowUnix() - lastCfgRead >= 30) {
		lastCfgRead := nowUnix()
		try NightAnnouncementCheck := IniRead(A_ScriptDir "\..\settings\nm_config.ini", "Status", "NightAnnouncementCheck", NightAnnouncementCheck)
	}
	if !startLogged {
		startLogged := 1
		nm_NightLog("night check started: announce=" NightAnnouncementCheck " stinger=" (IsSet(StingerCheck) ? StingerCheck : "?") " nmm=" (IsSet(NightMemoryMatchCheck) ? NightMemoryMatchCheck : "?"))
	}

	; Night detection always runs now (it used to stop when Stinger / Night Memory Match / Night announcement were all off,
	; which left the macro blind to night). Those options only decide what happens after night is detected.

	; Nighttime can change the scene to a uniform purple/blue shade, or leave it broadly dark.
	; The old day-image veto was too broad: one tiny daytime-looking patch could block every night sample.
	; only judge the lighting while gathering in a field (state 1) or at the hive converting (state 2); dark tunnels,
	; caves and other areas passed while travelling look like night but are not
	global state
	if (state = 1 || state = 2) {
		nightPatchFound := CheckBitmap("night", 16)
		nightSceneState := nm_NightSceneState(&medianLum, &meanLum)
		; Night is judged on a short moving window of readings rather than single frames: in a field at night the
		; brightness hovers around 55-85 with occasional brighter frames, while daytime stays above ~105. A near-black
		; frame (reset/loading fade) is ignored.
		static recent := []
		if (medianLum >= 30) {
			recent.Push([A_TickCount, medianLum])
			nowT := nowUnix()
			if (medianLum > 100) {
				lastBrightTime := nowT, firstDimTime := 0
				if (detectedAt && medianLum > 110 && ++brightRun >= 2) {
					nm_NightLog("NIGHT ENDED: bright again " (nowT - detectedAt) " s after it was detected (night lasts about 155 s)")
					detectedAt := 0
				}
			} else {
				brightRun := 0
				if !firstDimTime
					firstDimTime := nowT
			}
		}
		while (recent.Length && (A_TickCount - recent[1][1] > 30000 || recent.Length > 5))
			recent.RemoveAt(1)
		avgLum := 0, darkCount := 0
		for r in recent
			avgLum += r[2], darkCount += (r[2] <= 100) ? 1 : 0
		avgLum := recent.Length ? avgLum / recent.Length : 999
		if (recent.Length >= 5 && avgLum <= 90 && darkCount >= 4)
			nightConfidence := 6
		else if (recent.Length >= 3 && avgLum <= 100)
			nightConfidence := 2
		else
			nightConfidence := 0
		; log when the verdict changes and at most once a minute otherwise
		static lastLogKey := "", lastLogTime := 0
		logKey := nightPatchFound "/" nightSceneState "/" nightConfidence
		if (logKey != lastLogKey || nowUnix() - lastLogTime >= 60) {
			nm_NightLog("median=" Round(medianLum) " mean=" Round(meanLum) " avg" recent.Length "=" Round(avgLum) " scene=" nightSceneState " patch=" nightPatchFound " confidence=" nightConfidence)
			lastLogKey := logKey, lastLogTime := nowUnix()
		}

	} else {
		if (nightConfidence > 0)
			nightConfidence--
		; heartbeat so the log shows the check is alive even when nothing is being sampled
		if (nowUnix() - lastIdleLog >= 180) {
			lastIdleLog := nowUnix()
			nm_NightLog("idle: not gathering/converting (state=" state ")")
		}
	}

	; max confidence (first trigger) or within 5 mins of last detection means night
	night := (nightConfidence >= 6 || nowUnix()-NightLastDetected < 300) ? 1 : (nightConfidence > 1 ? 2 : 0)
	;tooltip "confidence: " nightConfidence "`nnight: " night "/" LastNightState
	if night = 1 {
		nightConfidence := 0
		if (nowUnix()-NightLastDetected > 300 || nowUnix()-NightLastDetected < 0) {
			NightLastDetected := detectedAt := nowUnix()
			brightRun := 0
			; the night began somewhere between the last bright reading and the first dim one, so the delay is a range
			minDelay := firstDimTime ? (detectedAt - firstDimTime) : "?"
			maxDelay := lastBrightTime ? (detectedAt - lastBrightTime) : "?"
			nm_NightLog("NIGHT DETECTED: " minDelay "-" maxDelay " s after it began (first dim reading " minDelay " s ago, last day reading " maxDelay " s ago); about " (maxDelay = "?" ? "?" : Max(0, 155 - maxDelay)) "-" (minDelay = "?" ? "?" : Max(0, 155 - minDelay)) " s of night left before the macro even reacts")
			if WinExist("natro_macro ahk_class AutoHotkey") {
				if StingerCheck || NightMemoryMatchCheck
					PostMessage 0x5552, 368, night
				Send_WM_COPYDATA("Detected: Night", "natro_macro ahk_class AutoHotkey")
			}
		}
	}

	if (WinExist("PlanterTimers.ahk ahk_class AutoHotkey") && (LastNightState != night))
		PostMessage 0x5552, 367, night

	; prevent excessive postmessages
	LastNightState := night

	CheckBitmap(time, variation){
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY + windowHeight//2 "|" windowWidth "|" windowHeight//2)
		
		for , v in bitmaps[time] 
			if (Gdip_ImageSearch(pBMScreen, v,,,,,,variation) = 1) {
				Gdip_DisposeImage(pBMScreen)
				return 1
			}
		
		Gdip_DisposeImage(pBMScreen)
		return 0
	}
}

; Night detection from the overall brightness of the game view.
; Calibrated on screenshots: in Pine Tree Forest the median brightness of the sampled points is ~117-130 by day
; and ~55-60 at night (hive wide view: ~110 day, ~62 night). The grid avoids the HUD (top-left buffs, top bars, the
; right-hand chat/log messages and the hotbar). The black night sky/background is very dark, so it pulls the median down.
; Returns 1 for a clearly dark (night) scene, 2 for a dim scene (possible dusk/dawn), 0 for day.
nm_NightSceneState(&medianLum := 0, &meanLum := 0) {
	global windowX, windowY, windowWidth, windowHeight
	medianLum := 0, meanLum := 0
	if (windowWidth < 400 || windowHeight < 300)
		return 0
	lums := [], total := 0
	for yRatio in [0.30, 0.38, 0.46, 0.54, 0.62, 0.70] {
		for xRatio in [0.18, 0.26, 0.34, 0.42, 0.50, 0.58, 0.66] {
			color := PixelGetColor(windowX + Round(windowWidth*xRatio), windowY + Round(windowHeight*yRatio))
			lum := 0.2126*((color >> 16) & 0xFF) + 0.7152*((color >> 8) & 0xFF) + 0.0722*(color & 0xFF)
			lums.Push(lum), total += lum
		}
	}
	meanLum := total / lums.Length
	; median via simple sort
	sorted := []
	for v in lums {
		pos := sorted.Length + 1
		for k, o in sorted {
			if (v < o) {
				pos := k
				break
			}
		}
		sorted.InsertAt(pos, v)
	}
	medianLum := sorted[(sorted.Length + 1) // 2]
	if (medianLum <= 80 && meanLum <= 90)
		return 1
	if (medianLum <= 95)
		return 2
	return 0
}
; small capped log of what the night check measured, for tuning (settings\night_scan_log.txt)
nm_NightLog(msg) {
	static lastMsgTime := 0
	try {
		logPath := A_ScriptDir "\..\settings\night_scan_log.txt"
		if (FileExist(logPath) && FileGetSize(logPath) > 131072)
			FileDelete logPath
		FileAppend FormatTime(A_Now, "yyyy-MM-dd HH:mm:ss") "  " msg "`n", logPath
	}
}

nm_backpackFullBarVisible() {
	global windowX, windowY, windowWidth, offsetY
	if (windowWidth < 600)
		return 0
	barStartX := windowX + windowWidth//2 + 59
	sampleY := windowY + offsetY + 6
	redHits := 0
	for xOffset in [214, 217, 219] {
		color := PixelGetColor(barStartX + xOffset, sampleY)
		r := (color >> 16) & 0xFF, g := (color >> 8) & 0xFF, b := color & 0xFF
		if (r >= 205 && g <= 80 && b <= 80)
			redHits++
	}
	return redHits >= 2
}

nm_backpackPercent(){
	static LastBackpackPercent:=""
	;WinGetPos , windowX, windowY, windowWidth, windowHeight, Roblox
	;UpperLeft X1 = windowWidth/2+59
	;UpperLeft Y1 = 3
	;LowerRight X2 = windowWidth/2+59+220
	;LowerRight Y2 = 3+5
	;Bar = 220 pixels wide = 11 pixels per 5%
	backpackColor := PixelGetColor(windowX+windowWidth//2+59+3, windowY+offsetY+6)
	BackpackPercent:=0

	if((backpackColor & 0xFF0000 <= 0x690000)) { ;less or equal to 50%
		if(backpackColor & 0xFF0000 <= 0x4B0000) { ;less or equal to 25%
			if(backpackColor & 0xFF0000 <= 0x420000) { ;less or equal to 10%
				if((backpackColor & 0xFF0000 <= 0x410000) && (backpackColor & 0x00FFFF <= 0x00FF80) && (backpackColor & 0x00FFFF > 0x00FF86)) { ;less or equal to 5%
					BackpackPercent:=0
				} else if((backpackColor & 0xFF0000 > 0x410000) && (backpackColor & 0x00FFFF <= 0x00FF80) && (backpackColor & 0x00FFFF > 0x00FC85)) { ;greater than 5%
					BackpackPercent:=5
				} else {
					BackpackPercent:=0
				}
			} else { ;greater than 10%
				if((backpackColor & 0xFF0000 <= 0x470000)) { ;less or equal to 20%
					if((backpackColor & 0xFF0000 <= 0x440000) && (backpackColor & 0x00FFFF <= 0x00FE85) && (backpackColor & 0x00FFFF > 0x00F984)) { ;less or equal to 15%
						BackpackPercent:=10
					} else if((backpackColor & 0xFF0000 > 0x440000) && (backpackColor & 0x00FFFF <= 0x00FB84) && (backpackColor & 0x00FFFF > 0x00F582)) { ;greater than 15%
						BackpackPercent:=15
					} else {
						BackpackPercent:=0
					}
				} else if((backpackColor & 0xFF0000 > 0x470000) && (backpackColor & 0x00FFFF <= 0x00F782) && (backpackColor & 0x00FFFF > 0x00F080)) { ;greater than 20%
					BackpackPercent:=20
				} else {
					BackpackPercent:=0
				}
			}
		} else { ;greater than 25%
			if(backpackColor & 0xFF0000 <= 0x5B0000) { ;less or equal to 40%
				if((backpackColor & 0xFF0000 <= 0x4F0000) && (backpackColor & 0x00FFFF <= 0x00F280) && (backpackColor & 0x00FFFF > 0x00EA7D)) { ;less or equal to 30%
					BackpackPercent:=25
				} else { ;greater than 30%
					if((backpackColor & 0xFF0000 <= 0x550000) && (backpackColor & 0x00FFFF <= 0x00EC7D) && (backpackColor & 0x00FFFF > 0x00E37A)) { ;less or equal to 35%
						BackpackPercent:=30
					} else if((backpackColor & 0xFF0000 > 0x550000) && (backpackColor & 0x00FFFF <= 0x00E57A) && (backpackColor & 0x00FFFF > 0x00DA76)) { ;greater than 35%
						BackpackPercent:=35
					} else {
						BackpackPercent:=0
					}
				}
			} else { ;greater than 40%
				if((backpackColor & 0xFF0000 <= 0x620000) && (backpackColor & 0x00FFFF <= 0x00DC76) && (backpackColor & 0x00FFFF > 0x00D072)) { ;less or equal to 45%
					BackpackPercent:=40
				} else if((backpackColor & 0xFF0000 > 0x620000) && (backpackColor & 0x00FFFF <= 0x00D272) && (backpackColor & 0x00FFFF > 0x00C66D)) { ;greater than 45%
					BackpackPercent:=45
				} else {
					BackpackPercent:=0
				}
			}
		}
	} else { ;greater than 50%
		if(backpackColor & 0xFF0000 <= 0x9C0000) { ;less or equal to 75%
			if(backpackColor & 0xFF0000 <= 0x850000) { ;less or equal to 65%
				if(backpackColor & 0xFF0000 <= 0x7B0000) { ;less or equal to 60%
					if((backpackColor & 0xFF0000 <= 0x720000) && (backpackColor & 0x00FFFF <= 0x00C86D) && (backpackColor & 0x00FFFF > 0x00BA68)) { ;less or equal to 55%
						BackpackPercent:=50
					} else if((backpackColor & 0xFF0000 > 0x720000) && (backpackColor & 0x00FFFF <= 0x00BC68) && (backpackColor & 0x00FFFF > 0x00AD62)) { ;greater than 55%
						BackpackPercent:=55
					} else {
						BackpackPercent:=0
					}
				} else if((backpackColor & 0xFF0000 > 0x7B0000) && (backpackColor & 0x00FFFF <= 0x00AF62) && (backpackColor & 0x00FFFF > 0x009E5C)) { ;greater than 60%
					BackpackPercent:=60
				} else {
					BackpackPercent:=0
				}
			} else { ;greater than 65%
				if((backpackColor & 0xFF0000 <= 0x900000) && (backpackColor & 0x00FFFF <= 0x00A05C) && (backpackColor & 0x00FFFF > 0x008F55)) { ;less or equal to 70%
					BackpackPercent:=65
				} else if((backpackColor & 0xFF0000 > 0x900000) && (backpackColor & 0x00FFFF <= 0x009155) && (backpackColor & 0x00FFFF > 0x007E4E)) { ;greater than 70%
					BackpackPercent:=70
				} else {
					BackpackPercent:=0
				}
			}
		} else { ;greater than 75%
			if((backpackColor & 0xFF0000 <= 0xC40000)) { ;less or equal to 90%
				if((backpackColor & 0xFF0000 <= 0xA90000) && (backpackColor & 0x00FFFF <= 0x00804E) && (backpackColor & 0x00FFFF > 0x006C46)) { ;less or equal to 80%
					BackpackPercent:=75
				} else { ;greater than 80%
					if((backpackColor & 0xFF0000 <= 0xB60000) && (backpackColor & 0x00FFFF <= 0x006E46) && (backpackColor & 0x00FFFF > 0x005A3F)) { ;less or equal to 85%
						BackpackPercent:=80
					} else if((backpackColor & 0xFF0000 > 0xB60000) && (backpackColor & 0x00FFFF <= 0x005D3F) && (backpackColor & 0x00FFFF > 0x004637)){ ;greater than 85%
						BackpackPercent:=85
					} else {
						BackpackPercent:=0
					}
				}
			} else { ;greater than 90%
				if((backpackColor & 0xFF0000 <= 0xD30000) && (backpackColor & 0x00FFFF <= 0x004A37) && (backpackColor & 0x00FFFF > 0x00322E)) { ;less or equal to 95%
					BackpackPercent:=90
				} else { ;greater than 95%
					if((backpackColor = 0xF70017) || ((backpackColor & 0xFF0000 >= 0xE00000) && (backpackColor & 0x00FFFF <= 0x002427) && (backpackColor & 0x00FFFF > 0x001000))) { ;is equal to 100%
						BackpackPercent:=100
					} else if((backpackColor & 0x00FFFF <= 0x00342E)){
						BackpackPercent:=95
					} else {
						BackpackPercent:=0
					}
				}
			}
		}
	}
	if nm_backpackFullBarVisible()
		BackpackPercent := 100
	if ((BackpackPercent != LastBackpackPercent) && WinExist("natro_macro ahk_class AutoHotkey")) {
		PostMessage 0x5555, 4, BackpackPercent
		LastBackpackPercent := BackpackPercent
	}
	Return BackpackPercent
}

nm_backpackPercentFilter(){
	static PackFilterArray:=[], LastBackpackPercentFiltered:="", i:=0, samplesize:=6 ;6 seconds (6 samples @ 1 sec intervals)

	; Sample the backpack once. A confirmed full bar bypasses the rolling average so gathering can stop immediately.
	packSample := nm_backpackPercent()
	if (packSample >= 100) {
		PackFilterArray := [100, 100, 100, 100, 100, 100]
	} else {
		;make room for new sample
		if (PackFilterArray.Length = samplesize)
			PackFilterArray.Pop()
		;get new sample
		PackFilterArray.InsertAt(1, packSample)
	}
	;calculate rolling average
	sum:=0
	for val in PackFilterArray {
		sum+=val
	}
	BackpackPercentFiltered:=Round(sum/PackFilterArray.Length)
	if ((i=0) && WinExist("StatMonitor.ahk ahk_class AutoHotkey")) {
		PostMessage 0x5557, BackpackPercentFiltered, 60 * A_Min + A_Sec
	}
	i:=Mod(i+1, 6)
	if (BackpackPercentFiltered != LastBackpackPercentFiltered) {
		if WinExist("natro_macro ahk_class AutoHotkey") {
			PostMessage 0x5555, 5, BackpackPercentFiltered
		}
		LastBackpackPercentFiltered := BackpackPercentFiltered
	}
}

nm_guidingStarDetect(){
	static LastGuidDetected:=0, fieldnames := ["PineTree", "Stump", "Bamboo", "BlueFlower", "MountainTop", "Cactus", "Coconut", "Pineapple", "Spider", "Pumpkin", "Dandelion", "Sunflower", "Clover", "Pepper", "Rose", "Strawberry", "Mushroom"]

	if ((AnnounceGuidingStar=0) || (nowUnix()-LastGuidDetected<10))
		return

	xi:=windowX+windowWidth//2
	yi:=windowY+windowHeight//2
	ww:=windowX+windowWidth
	wh:=windowY+windowHeight

	GSfound:=0
	Loop 2 {
		try
			result := ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*50 nm_image_assets\guiding_star_icon" A_Index ".png")
		catch
			return
		if (result = 1) {
			GSfound:=1
			break
		}
	}

	if(GSfound){
		for value in fieldnames {
			try
				result := ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*50 nm_image_assets\guiding_star_" value ".png")
			catch
				return
			if (result = 1) {
				if WinExist("natro_macro ahk_class AutoHotkey") {
					Send_WM_COPYDATA(value, "natro_macro ahk_class AutoHotkey", 1)
					LastGuidDetected := nowUnix()
					break
				}
			}
		}
	}
}

nm_dailyReconnect(){
	static LastDailyReconnect := 0
	if ((ReconnectHour = "") || (ReconnectMin = "") || (ReconnectInterval = "") || (nowUnix() - LastDailyReconnect < 60))
		return
	RChourUTC := Number(FormatTime(A_NowUTC, "HH"))
	RCminUTC := Number(FormatTime(A_NowUTC, "mm"))
	HourReady:=0
	Loop 24//ReconnectInterval
	{
		if (Mod(ReconnectHour+ReconnectInterval*(A_Index-1), 24)=RChourUTC)
		{
			HourReady:=1
			break
		}
	}
	if((Number(ReconnectMin)=RCminUTC) && HourReady && (MacroState = 2)) {
		LastDailyReconnect := nowUnix()
		if (hwnd := WinExist("natro_macro ahk_class AutoHotkey")) {
			Send_WM_COPYDATA("Closing: Roblox, Daily Reconnect", "ahk_id " hwnd)
			PostMessage 0x5557, 60, 1,, "ahk_id " hwnd
		}
	}
}

nm_EmergencyBalloon(){
	static LastEmergency:=0
	if ((EmergencyBalloonPingCheck = 1) && (ConvertBalloon != "Never") && (nowUnix() - LastEmergency > 60) && ((time := nowUnix() - LastConvertBalloon) > 2700) && (time < 3600))
	{
		if WinExist("natro_macro ahk_class AutoHotkey") {
			duration := DurationFromSeconds(time, "m'm' ss's'")
			Send_WM_COPYDATA("Detected: No Balloon Convert in " duration, "natro_macro ahk_class AutoHotkey")
			LastEmergency := nowUnix()
		}
	}
}

nm_sendHeartbeat(*){
	Critical
	if WinExist("Heartbeat.ahk ahk_class AutoHotkey") {
		PostMessage 0x5556, 2
	}
	return 0
}

nm_setGlobalInt(wParam, lParam, *)
{
	global
	Critical
	; enumeration
	#Include "%A_ScriptDir%\..\lib\enum\EnumInt.ahk"

	local var := arr[wParam]
	try %var% := lParam
	return 0
}

nm_setGlobalStr(wParam, lParam, *)
{
	global
	Critical
	; enumeration
	#Include "%A_ScriptDir%\..\lib\enum\EnumStr.ahk"
	static sections := ["Boost","Collect","Gather","Planters","Quests","Settings","Status","Blender","Shrine"]

	local var := arr[wParam], section := sections[lParam]
	try %var% := IniRead("settings\nm_config.ini", section, var)
	return 0
}

Send_WM_COPYDATA(StringToSend, TargetScriptTitle, wParam:=0)
{
    CopyDataStruct := Buffer(3*A_PtrSize)
    SizeInBytes := (StrLen(StringToSend) + 1) * 2
    NumPut("Ptr", SizeInBytes
		, "Ptr", StrPtr(StringToSend)
		, CopyDataStruct, A_PtrSize)

	try
		s := SendMessage(0x004A, wParam, CopyDataStruct,, TargetScriptTitle)
	catch
		return -1
	else
		return s
}
