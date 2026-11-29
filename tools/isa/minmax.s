// v_minmax_f32 (gfx11-only VOP3, ACO fuses min(max(a,b),c)): result min(max(2,1),3) = 2
	v_mov_b32 v2, 2.0
	v_mov_b32 v3, 1.0
	v_mov_b32 v4, 4.0
	v_minmax_f32 v1, v2, v3, v4
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
