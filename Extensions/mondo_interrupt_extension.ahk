#Requires AutoHotkey v2.0

mondointerrupt_SpawnHour(utcNow := "") {
	if (utcNow = "")
		utcNow := A_NowUTC
	utcMin := FormatTime(utcNow, "m") + 0
	spawnHour := SubStr(utcNow, 1, 10) . "0000"
	; :59 and the following :00 through :14 belong to the SAME spawn.
	if (utcMin = 59)
		return DateAdd(spawnHour, 1, "Hours")
	return (utcMin <= 14) ? spawnHour : ""
}

mondointerrupt_ShouldTrigger() {
	global MondoInterruptCheck, MondoBuffCheck, MondoAction

	if !(MondoInterruptCheck = 1 && MondoBuffCheck = 1 && MondoAction = "Buff")
		return false

	spawnHour := mondointerrupt_SpawnHour()
	if (spawnHour = "")
		return false
	; Eligibility depends on a visit, never on detecting a kill or receiving a buff.
	lastVisit := IniRead("settings\nm_config.ini", "MondoInterrupt", "LastVisitedSpawnUTC", "")
	return (spawnHour != lastVisit)
}

mondointerrupt_ReturnToHiveAndConvert() {
	nm_setStatus("Traveling", "Returning from Mondo Interrupt")
	nm_Reset(2, 2000, 0, 1)
	findHiveSlot := nm_findHiveSlot
	return (findHiveSlot.MaxParams >= 2) ? findHiveSlot.Call(1, 0) : findHiveSlot.Call()
}

mondointerrupt_TryPreExitGlitter(fieldName) {
	global GlitterKey, LastGlitter, GatherFieldBoostedStart, fieldOverrideReason, BoostLeaseNearDiscordNotice

	if !nm_IsBoostLeaseNearWindow(105)
		return false

	nm_SpamGlitterKey()
	nm_DebugGlitterPress("Mondo Interrupt (105s Window)", fieldName)
	LastGlitter := nowUnix()
	GatherFieldBoostedStart := LastGlitter
	fieldOverrideReason := "Boost"
	BoostLeaseNearDiscordNotice := 0
	IniWrite LastGlitter, "settings\nm_config.ini", "Boost", "LastGlitter"
	IniWrite fieldName, "settings\nm_config.ini", "Boost", "LastBoostedField"
	IniWrite GatherFieldBoostedStart, "settings\nm_config.ini", "Boost", "LastBoostedTime"
	return true
}

mondointerrupt_Handle() {
	global youDied, CurrentField, LastMondoBuff

	if !mondointerrupt_ShouldTrigger()
		return false

	spawnHour := mondointerrupt_SpawnHour()
	if (spawnHour = "")
		return false
	returnAt := DateAdd(spawnHour, 10, "Seconds")

	; Reserve this spawn BEFORE any travel/reset helper can interrupt execution.
	; Persist it so restarting the macro cannot retry the same spawn either.
	IniWrite spawnHour, "settings\nm_config.ini", "MondoInterrupt", "LastVisitedSpawnUTC"
	; Keep the parent macro's existing cooldown informed of this attempt too.
	LastMondoBuff := nowUnix()
	IniWrite LastMondoBuff, "settings\nm_config.ini", "Collect", "LastMondoBuff"

	nm_updateAction("Mondo Interrupt")
	mondointerrupt_TryPreExitGlitter(CurrentField)
	nm_setStatus("Traveling", "Mondo Interrupt (Mountain Top)")
	nm_Reset(0, 2000, 0)
	nm_gotoField("Mountain Top")

	; Return at HH:00:05 UTC, or immediately if travel finished after it.
	; Death ends the wait early so the hive-return routine can recover.
	nm_setStatus("Waiting", "Mondo Interrupt (until 5 seconds past the hour)")
	while (A_NowUTC < returnAt) {
		if youDied
			break
		Sleep 100
	}

	; Update before returning: the reset helper may not resume this function.
	LastMondoBuff := nowUnix()
	IniWrite LastMondoBuff, "settings\nm_config.ini", "Collect", "LastMondoBuff"
	mondointerrupt_ReturnToHiveAndConvert()
	return true
}
