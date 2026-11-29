// v_rcp_f32 from an SGPR set by s_mov
	s_mov_b32 s29, 2.0
	v_rcp_f32 v1, s29
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
