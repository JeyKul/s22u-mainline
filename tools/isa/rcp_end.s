// v_rcp_f32 result never used, wave ends right after it (the bisect cut)
	v_mov_b32 v1, 0x77
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_mov_b32 s29, 2.0
	v_rcp_f32 v65, s29
	s_endpgm
