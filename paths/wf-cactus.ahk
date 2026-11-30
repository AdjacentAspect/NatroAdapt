nm_Walk(2.5, RightKey)
nm_Walk(20, FwdKey)
nm_Walk(10, FwdKey, LeftKey)
nm_Walk(130, RightKey)
send "{" RotRight " 2}"

switch HiveSlot
    {
    case 3:
    nm_Walk(1.9, LeftKey)
    nm_Walk(2.7, BackKey) ;center on hive pad 3

    default:
    nm_Walk(1.5, BackKey) ;walk backwards to avoid thicker hives
    nm_Walk(35, RightKey) ;walk to ramp
    nm_Walk(4, BackKey, LeftKey) ;hive pad
    }

; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
; [2026-11-19/Adjacent] modified for Cacti pattern