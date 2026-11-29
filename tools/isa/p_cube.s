// probe: cube
	v_mov_b32 v2, 1.0
	v_mov_b32 v3, 0.5
	v_mov_b32 v4, 0.25
	v_cubeid_f32 v1, v2, v3, v4
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
