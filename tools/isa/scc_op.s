// s_mul_i32 with src_scc as an operand (ACO emits it for x * (cond ? 1 : 0)); stores the result
	s_mov_b32 s7, 5
	s_cmp_eq_u32 s7, 5
	s_mul_i32 s7, s7, src_scc
	v_mov_b32 v1, s7
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
