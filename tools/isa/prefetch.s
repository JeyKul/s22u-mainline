// s_set_inst_prefetch_distance (ACO emits it around loops on gfx10.3+) before a short loop
	s_mov_b32 s7, 0
	s_set_inst_prefetch_distance 0x3
loop:
	s_add_u32 s7, s7, 1
	s_cmp_lt_u32 s7, 100
	s_cbranch_scc1 loop
	s_set_inst_prefetch_distance 0x2
	v_mov_b32 v1, s7
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_endpgm
