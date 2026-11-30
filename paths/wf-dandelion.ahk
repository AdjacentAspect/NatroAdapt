send "{" RotRight " 2}"
nm_Walk(13.5, FwdKey)
nm_Walk(20, LeftKey)
nm_Walk(42, RightKey)

switch HiveSlot
{
	case 3:
	nm_Walk(28, FwdKey)
	nm_Walk(2.7, BackKey) ;center on hive pad 3

	default:
	nm_Walk(40, FwdKey, RightKey)
	nm_Walk(4, BackKey, LeftKey) ;hive pad
}

; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
; [2024-02-08/misc] Modified to improve compatibility with variable return path start locations, e.g. planter
; [2026-11-18/Adjacent] Optimised return to hive
