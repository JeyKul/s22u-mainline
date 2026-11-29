// v_rcp_f32 from a VGPR
	v_mov_b32 v2, 2.0
	v_rcp_f32 v1, v2
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
