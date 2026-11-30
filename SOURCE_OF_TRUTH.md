# User 6 NatroAdapt source of truth

The current adapted AutoHotkey v2 files in this folder are the maintained source. In particular, `submacros/natro_macro.ahk` is the active macro entry point, with supporting code maintained in `lib/`, `Extensions/`, and `submacros/`.

`patcher.ahk` and `patch_log.txt` are historical artifacts from 30 September 2026. Do not run the old patcher against this working folder: it predates later edits and can replace or duplicate them. Make future changes as small source edits and review the Git diff before use.

Runtime settings and diagnostic logs are excluded from Git so account-specific configuration and generated data stay local.