/*
TadSync Status Extension for Natro Macro
Handles Discord field following communication

This file contains Status.ahk TadSync functionality.
Include this in Status.ahk via the patch script.

Original TadSync by aquaticcreeper
Patch/custom work Made by @definetlynotray on discord
*/

; ===== FIELD MAPS FOR TADSYNC (STATUS) =====
; Made by @definetlynotray on discord

tadsync_status_InitFieldMaps() {
	global index_field_map, field_index_map
	
	; Check if already initialized
	if IsSet(index_field_map) && index_field_map.Count > 0
		return
	
	index_field_map := Map()
	index_field_map[1] := "Bamboo"
	index_field_map[2] := "Blue Flower"
	index_field_map[3] := "Cactus"
	index_field_map[4] := "Clover"
	index_field_map[5] := "Coconut"
	index_field_map[6] := "Dandelion"
	index_field_map[7] := "Mountain Top"
	index_field_map[8] := "Mushroom"
	index_field_map[9] := "Pepper"
	index_field_map[10] := "Pineapple"
	index_field_map[11] := "Pine Tree"
	index_field_map[12] := "Pumpkin"
	index_field_map[13] := "Rose"
	index_field_map[14] := "Spider"
	index_field_map[15] := "Strawberry"
	index_field_map[16] := "Stump"
	index_field_map[17] := "Sunflower"

	field_index_map := Map(), field_index_map.CaseSense := 0
	field_index_map["bamboo"] := 1
	field_index_map["blueflower"] := 2
	field_index_map["cactus"] := 3
	field_index_map["clover"] := 4
	field_index_map["coconut"] := 5
	field_index_map["dandelion"] := 6
	field_index_map["mountaintop"] := 7
	field_index_map["mushroom"] := 8
	field_index_map["pepper"] := 9
	field_index_map["pineapple"] := 10
	field_index_map["pinetree"] := 11
	field_index_map["pumpkin"] := 12
	field_index_map["rose"] := 13
	field_index_map["spider"] := 14
	field_index_map["strawberry"] := 15
	field_index_map["stump"] := 16
	field_index_map["sunflower"] := 17
}

; Initialize on load
tadsync_status_InitFieldMaps()

; Read TadSync settings from INI file (since they may not be passed as args)
tadsync_InitSettings() {
	global FieldFollowingCheck, FieldFollowingFollowMode, FieldFollowingMaxTime, FieldFollowingChannelID, FieldFollowingHiveRedirect, FieldFollowingQuestBoostCheck
	static iniPath := A_ScriptDir "\..\settings\nm_config.ini"
	
	; Only init if not already set via args
	if !IsSet(FieldFollowingCheck) || FieldFollowingCheck = ""
		FieldFollowingCheck := IniRead(iniPath, "Extensions", "FieldFollowingCheck", 0)
	if !IsSet(FieldFollowingFollowMode) || FieldFollowingFollowMode = ""
		FieldFollowingFollowMode := IniRead(iniPath, "Extensions", "FieldFollowingFollowMode", "Follower")
	if !IsSet(FieldFollowingMaxTime) || FieldFollowingMaxTime = ""
		FieldFollowingMaxTime := IniRead(iniPath, "Extensions", "FieldFollowingMaxTime", 600)
	if !IsSet(FieldFollowingChannelID) || FieldFollowingChannelID = ""
		FieldFollowingChannelID := IniRead(iniPath, "Extensions", "FieldFollowingChannelID", "")
	if !IsSet(FieldFollowingHiveRedirect) || FieldFollowingHiveRedirect = ""
		FieldFollowingHiveRedirect := IniRead(iniPath, "Extensions", "FieldFollowingHiveRedirect", "Blue Flower")
	if !IsSet(FieldFollowingQuestBoostCheck) || FieldFollowingQuestBoostCheck = ""
		FieldFollowingQuestBoostCheck := IniRead(iniPath, "Extensions", "FieldFollowingQuestBoostCheck", 0)
}
tadsync_InitSettings()

tadsync_status_ShouldReadFollowCommands() {
	global FieldFollowingFollowMode

	return (FieldFollowingFollowMode = "Follower" || FieldFollowingFollowMode = "Guiding")
}

tadsync_status_ResolveFollowTarget(field) {
	; Made by @definetlynotray on discord - guiding remap behavior
	global FieldFollowingFollowMode, FieldFollowingHiveRedirect, field_index_map

	field_lower := StrLower(Trim(field))
	if (field_lower = "")
		return ""

	if (FieldFollowingFollowMode = "Guiding") {
		if (field_lower = "bamboo")
			return "pineapple"
		if (field_lower = "pinetree")
			return "rose"
		if (field_lower = "blueflower")
			return "mushroom"
		return ""
	}

	if (field_lower = "hive")
		return tadsync_status_NormalizeHiveRedirect(FieldFollowingHiveRedirect)

	return field_index_map.Has(field_lower) ? field_lower : ""
}

tadsync_status_NormalizeHiveRedirect(value) {
	static allowed := Map("blueflower", "blueflower", "bamboo", "bamboo", "pinetree", "pinetree", "hive", "hive")
	key := StrLower(StrReplace(Trim(value), " ", ""))
	if !allowed.Has(key)
		return "blueflower"
	return allowed[key]
}

; ===== GET FOLLOWING FIELD FROM DISCORD =====
; Called periodically in main loop when FieldFollowingCheck is enabled
; Made by @definetlynotray on discord

; Compare Discord snowflake IDs as strings so selection does not depend on API ordering.
tadsync_status_IsNewerMessageId(candidate, previous) {
	candidate := Trim(candidate "")
	previous := Trim(previous "")
	if !RegExMatch(candidate, "^\d+$")
		return false
	if (previous = "" || !RegExMatch(previous, "^\d+$"))
		return true
	if (StrLen(candidate) != StrLen(previous))
		return StrLen(candidate) > StrLen(previous)
	return StrCompare(candidate, previous, true) > 0
}

aq_getFollowingField()
{
	global FieldFollowingFollowMode, FieldFollowingChannelID, FieldFollowingQuestBoostCheck, MacroState, field_index_map
	static last_message_id := ""
	static initialized := false
	static debugLog := A_ScriptDir "\tadsync_debug.txt"

	if (!FieldFollowingChannelID)
		return

	messages := discord.GetRecentMessages(FieldFollowingChannelID)
	if (!messages || !IsObject(messages) || messages.Length = 0) {
		tadsync_status_DebugLog(A_Now " - No messages or empty response" Chr(10), debugLog)
		return
	}

	firstRead := !initialized
	if (firstRead)
		initialized := true

	; Discord can return a batch in either order. Track the highest snowflake and
	; choose the newest unseen FollowTo announcement, instead of the first item.
	newest_id := last_message_id
	latest_follow_message := ""
	latest_follow_id := ""

	for message in messages {
		if (!IsObject(message) || !message.Has("id"))
			continue

		msg_id := Trim(message["id"] "")
		if tadsync_status_IsNewerMessageId(msg_id, newest_id)
			newest_id := msg_id

		if (last_message_id != "" && !tadsync_status_IsNewerMessageId(msg_id, last_message_id))
			continue

		msg_content := message.Has("content") ? message["content"] "" : ""
		tadsync_status_DebugLog(A_Now " - Checking new msg " msg_id ": " msg_content Chr(10), debugLog)

		if (tadsync_status_ShouldReadFollowCommands() && InStr(msg_content, "FollowTo")) {
			if (latest_follow_id = "" || tadsync_status_IsNewerMessageId(msg_id, latest_follow_id)) {
				latest_follow_message := message
				latest_follow_id := msg_id
			}
		}
	}

	if (StrCompare(newest_id, last_message_id, true) = 0)
		return

	if (firstRead && !FieldFollowingQuestBoostCheck) {
		last_message_id := newest_id
		tadsync_status_DebugLog(A_Now " - Initialized with latest msg ID: " newest_id Chr(10), debugLog)
		return
	}

	if (firstRead)
		tadsync_status_DebugLog(A_Now " - Selective follow initialized; latest msg ID: " newest_id Chr(10), debugLog)
	else
		tadsync_status_DebugLog(A_Now " - New messages. Latest: " newest_id " Last: " last_message_id Chr(10), debugLog)

	if IsObject(latest_follow_message) {
		msg_content := latest_follow_message.Has("content") ? latest_follow_message["content"] "" : ""
		tadsync_status_DebugLog(A_Now " - Applying newest FollowTo msg " latest_follow_id ": " msg_content Chr(10), debugLog)

		parts := StrSplit(Trim(msg_content), " ")
		field := (parts.Length >= 2) ? parts[2] : ""
		field_lower := StrLower(field)
		target_field := tadsync_status_ResolveFollowTarget(field)
		tadsync_status_DebugLog(A_Now " - Latest FollowTo field: " field " Lower: " field_lower " Target: " target_field " Mode: " FieldFollowingFollowMode " MacroState: " MacroState Chr(10), debugLog)

		if (field && target_field != "" && MacroState > 0) {
			followActivity := !FieldFollowingQuestBoostCheck
			if (FieldFollowingQuestBoostCheck && parts.Length > 2) {
				activityTagCount := parts.Length - 2
				Loop activityTagCount {
					activityTag := StrLower(parts[A_Index + 2])
					if (activityTag = "boost" || activityTag = "petalquest" || activityTag = "buckoquest" || activityTag = "rileyquest") {
						followActivity := true
						break
					}
				}
			}

			DetectHiddenWindows 1
			if WinExist("natro_macro ahk_class AutoHotkey") {
				if !followActivity {
					PostMessage 0x555C, 1
					tadsync_status_DebugLog(A_Now " - Sent follow release; latest leader activity is not selected" Chr(10), debugLog)
				} else if (target_field = "hive") {
					PostMessage 0x555B, 1
					tadsync_status_DebugLog(A_Now " - Sent hive standby directive to natro_macro" Chr(10), debugLog)
				} else {
					field_idx := field_index_map[target_field]
					tadsync_status_DebugLog(A_Now " - Sending latest field index " field_idx " to natro_macro (target: " target_field ")" Chr(10), debugLog)
					PostMessage 0x555A, field_idx
					tadsync_status_DebugLog(A_Now " - PostMessage sent" Chr(10), debugLog)
				}
			} else {
				tadsync_status_DebugLog(A_Now " - natro_macro window NOT FOUND" Chr(10), debugLog)
			}
			DetectHiddenWindows 0
		}
	}

	; Advance to the newest message in the batch so older announcements cannot
	; be replayed on the next poll.
	last_message_id := newest_id
}


tadsync_status_DebugLog(message, logPath) {
	static debugEnabled := false ; Set true temporarily when diagnosing follower behavior.
	static maxBytes := 1024 * 1024
	try {
		if (FileExist(logPath) && FileGetSize(logPath) > maxBytes) {
			rotatedPath := logPath ".old"
			if FileExist(rotatedPath)
				FileDelete rotatedPath
			FileMove logPath, rotatedPath, 1
		}
		if !debugEnabled
			return
		FileAppend(message, logPath, "UTF-8")
	}
}
; ===== ANNOUNCE FIELD TO DISCORD =====
; Called via OnMessage 0x5561 when leader announces field change

aq_announce(wParam, lParam := 0, *)
{
	global FieldFollowingChannelID, index_field_map
	fieldarg := StrReplace(index_field_map[wParam], " ")
	activityTags := ""
	if (lParam & 1)
		activityTags .= " Boost"
	if (lParam & 2)
		activityTags .= " PetalQuest"
	if (lParam & 4)
		activityTags .= " BuckoQuest"
	if (lParam & 8)
		activityTags .= " RileyQuest"
	if (activityTags = "")
		activityTags := " Field"

	payload_json := '{"content": "FollowTo ' fieldarg activityTags '"}'
	discord.SendMessageAPI(payload_json, "application/json", FieldFollowingChannelID)
}

aq_announceHiveStandby(wParam, *)
{
	global FieldFollowingChannelID

	payload_json := '{"content": "FollowTo Hive"}'
	discord.SendMessageAPI(payload_json, "application/json", FieldFollowingChannelID)
}

