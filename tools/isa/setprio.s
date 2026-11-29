// s_setprio up and down, then a store
	s_setprio 3
	v_mov_b32 v1, 0x5e7
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_setprio 0
	s_endpgm
