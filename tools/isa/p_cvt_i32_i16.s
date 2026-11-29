// probe: cvt_i32_i16
	v_mov_b32 v2, 0xffff8000
	v_cvt_i32_i16 v1, v2.l
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
