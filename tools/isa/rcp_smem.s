// v_rcp_f32 from an SGPR loaded by s_load (as in the GravityMark shader), then s_endpgm
	s_load_b32 s29, s[0:1], 0x100
	s_waitcnt lgkmcnt(0)
	v_rcp_f32 v1, s29
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
