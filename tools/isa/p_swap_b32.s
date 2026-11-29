// probe: swap_b32
	v_mov_b32 v1, 0x111
	v_mov_b32 v2, 0x222
	v_swap_b32 v1, v2
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
