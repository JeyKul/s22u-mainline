// v_maxmin_f32 (gfx11-only VOP3)
	v_mov_b32 v2, 2.0
	v_mov_b32 v3, 1.0
	v_mov_b32 v4, 4.0
	v_maxmin_f32 v1, v2, v3, v4
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
