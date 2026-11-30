; looking towards polar bear's direction

loop reps{
	; alignment
	nm_Walk(2, RightKey)
	nm_Walk(20, FwdKey)
	nm_Walk(11, FwdKey, LeftKey)
	
	; away
	nm_Walk(5.5, BackKey)
	nm_Walk(3.5, LeftKey)
	nm_Walk(10, BackKey)
	nm_Walk(2, RightKey)
	nm_Walk(10, FwdKey)
	nm_Walk(2, RightKey)
	nm_Walk(10, BackKey)
}

; by AdjacentAspect