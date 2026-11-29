// the same without src_scc (s_cselect), as reference
	s_mov_b32 s7, 5
	s_cmp_eq_u32 s7, 5
	s_cselect_b32 s7, s7, 0
	v_mov_b32 v1, s7
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
