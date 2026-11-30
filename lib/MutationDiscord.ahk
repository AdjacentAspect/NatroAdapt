; Per-prompt Discord control. Never changes a feeding decision on network failure.
class MutationDiscord {
    __New(decide, status, message) {
        this.decide := decide, this.status := status, this.closed := false
        this.request := 0, this.messageID := "", this.cursor := "", this.nextPoll := 0
        this.tickFn := ObjBindMethod(this, "Tick")
        this.phase := "post", this.body := "", this.contentType := "application/json"
        cfg := A_WorkingDir "\settings\nm_config.ini"
        this.userID := Trim(IniRead(cfg, "Status", "discordUID", ""))
        this.userID := RegExReplace(this.userID, "^<@!?(\d+)>$", "$1")
        if !RegExMatch(this.userID, "^\d{17,20}$")
            this.userID := IniRead(A_WorkingDir "\settings\mutation_discord.ini", "Mutation", "UserID", "")
        this.channel := Trim(IniRead(cfg, "Status", "MainChannelID", ""))
        this.token := IniRead(cfg, "Status", "BotToken", "")
        this.prefix := IniRead(cfg, "Status", "commandPrefix", "?")
        if (IniRead(cfg,"Status","DiscordMode",0) != 1 || !IniRead(cfg,"Status","DiscordCheck",0)
            || !IniRead(cfg,"Status","MainChannelCheck",0) || !this.token
            || !RegExMatch(this.channel,"^\d{17,20}$") || !RegExMatch(this.userID,"^\d{17,20}$")) {
            this.status.Call("Discord not configured: use the local buttons.")
            return
        }
        global windowX, windowY, windowWidth, windowHeight
        bitmap := 0
        try {
            if !GetRobloxClientPos()
                throw Error("No game window")
            bitmap := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
            if !bitmap
                throw Error("No screenshot")
            SplitPath A_WorkingDir, &folder
            content := "Natro mutation review | " A_UserName " / " folder "`n<@" this.userID "> Reply to THIS screenshot with " this.prefix "keep or " this.prefix "replace. Commands work only while this prompt is open."
            payload := Map("content",content,"allowed_mentions",Map("parse",[],"users",[this.userID]),
                "embeds",[Map("description",SubStr(message,1,4000),"image",Map("url","attachment://ss.png"))])
            MutationDiscord.CreateFormData(&body, &contentType, [Map("name","payload_json","content-type","application/json","content",JSON.stringify(payload)),
                Map("name","files[0]","filename","ss.png","content-type","image/png","pBitmap",bitmap)])
            this.body := body, this.contentType := contentType
            this.Begin("POST", "", body, contentType)
            this.status.Call("Sending mutation screenshot to Discord...")
        } catch {
            this.status.Call("Discord screenshot could not be sent: use the local buttons.")
            this.Close()
        } finally {
            if bitmap
                Gdip_DisposeImage(bitmap)
        }
    }

    Start() {
        if !this.closed && this.request
            SetTimer this.tickFn, 250
    }

    Begin(method, suffix, body := "", contentType := "application/json") {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(5000,5000,5000,5000)
        req.Open(method, "https://discord.com/api/v10/channels/" this.channel "/messages" suffix, true)
        req.SetRequestHeader("Authorization", "Bot " this.token)
        req.SetRequestHeader("User-Agent", "DiscordBot (Natro, 1.0)")
        if method != "GET"
            req.SetRequestHeader("Content-Type", contentType)
        this.request := req, this.started := A_TickCount
        req.Send(body)
    }

    Tick() {
        if this.closed
            return
        try {
            if !this.request {
                if A_TickCount < this.nextPoll
                    return
                if this.phase = "post"
                    this.Begin("POST", "", this.body, this.contentType)
                else
                    this.Begin("GET", "?after=" this.cursor "&limit=100")
                return
            }
            if !this.request.WaitForResponse(0) {
                if A_TickCount-this.started > 12000
                    throw Error("Timeout")
                return
            }
            req := this.request, this.request := 0
            code := req.Status
            if code = 429 {
                data := JSON.parse(req.ResponseText)
                this.nextPoll := A_TickCount+Max(1000,Ceil(data["retry_after"]*1000))
                this.status.Call("Discord rate limited: waiting; local buttons still work.")
                return
            }
            if code < 200 || code >= 300 {
                if this.phase = "poll" && code >= 500 {
                    this.nextPoll := A_TickCount+10000
                    this.status.Call("Discord unavailable: retrying; local buttons still work.")
                    return
                }
                this.status.Call("Discord HTTP " code ": use the local buttons.")
                this.Close()
                return
            }
            data := JSON.parse(req.ResponseText)
            delay := 3000
            try {
                if req.GetResponseHeader("X-RateLimit-Remaining") = "0"
                    delay := Max(delay,Ceil(req.GetResponseHeader("X-RateLimit-Reset-After")*1000))
            }
            this.nextPoll := A_TickCount+delay
            if this.phase = "post" {
                this.messageID := data["id"], this.cursor := this.messageID
                this.phase := "poll", this.body := ""
                this.status.Call("Discord ready: reply to the screenshot to Keep or Replace.")
                return
            }
            if !(data is Array)
                throw Error("Invalid reply list")
            ; Discord returns newest first. Process oldest first: first valid decision wins.
            Loop data.Length {
                msg := data[data.Length-A_Index+1]
                action := MutationDiscord.MatchReply(msg,this.userID,this.channel,this.messageID,this.prefix)
                this.cursor := msg["id"]
                if action {
                    this.Close()
                    this.decide.Call(action = "keep")
                    return
                }
            }
            this.status.Call("Discord ready: reply to the screenshot to Keep or Replace.")
        } catch {
            if this.request
                try this.request.Abort()
            this.request := 0
            if this.phase = "post" {
                ; A POST may have succeeded despite a lost response. Do not duplicate it.
                this.status.Call("Discord send unconfirmed: use the local buttons.")
                this.Close()
            } else {
                this.nextPoll := A_TickCount+10000
                this.status.Call("Discord connection lost: retrying; local buttons still work.")
            }
        }
    }

    static MatchReply(msg, userID, channel, messageID, prefix) {
        try {
            if (msg["author"]["id"] != userID || msg["channel_id"] != channel
                || msg["author"].Get("bot",false) || msg.Has("webhook_id")
                || msg["message_reference"]["message_id"] != messageID)
                return ""
            content := StrLower(Trim(msg["content"]))
            if content = StrLower(prefix "keep")
                return "keep"
            if content = StrLower(prefix "replace")
                return "replace"
        }
        return ""
    }

    Close() {
        this.closed := true
        SetTimer this.tickFn, 0
        if this.request
            try this.request.Abort()
        this.request := 0
    }

    ; Multipart encoder reused from Natro lib/Discord.ahk (SP).
	static CreateFormData(&retData, &contentType, fields)
	{
		static chars := "0|1|2|3|4|5|6|7|8|9|a|b|c|d|e|f|g|h|i|j|k|l|m|n|o|p|q|r|s|t|u|v|w|x|y|z"

		chars := Sort(chars, "D| Random")
		boundary := SubStr(StrReplace(chars, "|"), 1, 12)
		hData := DllCall("GlobalAlloc", "UInt", 0x2, "UPtr", 0, "Ptr")
		DllCall("ole32\CreateStreamOnHGlobal", "Ptr", hData, "Int", 0, "PtrP", &pStream:=0, "UInt")

		for field in fields
		{
			str :=
			(
			'

			------------------------------' boundary '
			Content-Disposition: form-data; name="' field["name"] '"' (field.Has("filename") ? ('; filename="' field["filename"] '"') : "") '
			Content-Type: ' field["content-type"] '

			' (field.Has("content") ? (field["content"] "`r`n") : "")
			)

			utf8 := Buffer(length := StrPut(str, "UTF-8") - 1), StrPut(str, utf8, length, "UTF-8")
			DllCall("shlwapi\IStream_Write", "Ptr", pStream, "Ptr", utf8.Ptr, "UInt", length, "UInt")

			if field.Has("pBitmap")
			{
				try
				{
					pFileStream := Gdip_SaveBitmapToStream(field["pBitmap"])
					DllCall("shlwapi\IStream_Size", "Ptr", pFileStream, "UInt64P", &size:=0, "UInt")
					DllCall("shlwapi\IStream_Reset", "Ptr", pFileStream, "UInt")
					DllCall("shlwapi\IStream_Copy", "Ptr", pFileStream, "Ptr", pStream, "UInt", size, "UInt")
					ObjRelease(pFileStream)
				}
			}

			if field.Has("file")
			{
				DllCall("shlwapi\SHCreateStreamOnFileEx", "WStr", field["file"], "Int", 0, "UInt", 0x80, "Int", 0, "Ptr", 0, "PtrP", &pFileStream:=0)
				DllCall("shlwapi\IStream_Size", "Ptr", pFileStream, "UInt64P", &size:=0, "UInt")
				DllCall("shlwapi\IStream_Copy", "Ptr", pFileStream, "Ptr", pStream, "UInt", size, "UInt")
				ObjRelease(pFileStream)
			}
		}

		str :=
		(
		'

		------------------------------' boundary '--
		'
		)

		utf8 := Buffer(length := StrPut(str, "UTF-8") - 1), StrPut(str, utf8, length, "UTF-8")
		DllCall("shlwapi\IStream_Write", "Ptr", pStream, "Ptr", utf8.Ptr, "UInt", length, "UInt")
		ObjRelease(pStream)

		pData := DllCall("GlobalLock", "Ptr", hData, "Ptr")
		size := DllCall("GlobalSize", "Ptr", pData, "UPtr")

		retData := ComObjArray(0x11, size)
		pvData := NumGet(ComObjValue(retData), 8 + A_PtrSize, "Ptr")
		DllCall("RtlMoveMemory", "Ptr", pvData, "Ptr", pData, "Ptr", size)

		DllCall("GlobalUnlock", "Ptr", hData)
		DllCall("GlobalFree", "Ptr", hData, "Ptr")
		contentType := "multipart/form-data; boundary=----------------------------" boundary
	}
}
