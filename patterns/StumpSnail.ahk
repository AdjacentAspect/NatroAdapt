; Stump snail attack pattern (same route the macro walks while fighting the snail)
; each leg is 2.5 or 5 tiles; the route ends where it started

loop reps {
	nm_Walk(2.5, RightKey)
	nm_Walk(2.5, FwdKey)
	nm_Walk(2.5, LeftKey)
	nm_Walk(5, BackKey)
	nm_Walk(2.5, LeftKey)
	nm_Walk(2.5, FwdKey)
	nm_Walk(5, RightKey)
	nm_Walk(2.5, BackKey)
	nm_Walk(2.5, LeftKey)
	nm_Walk(5, FwdKey)
	nm_Walk(2.5, LeftKey)
	nm_Walk(2.5, BackKey)
	nm_Walk(2.5, RightKey)
}
