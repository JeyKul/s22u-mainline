// wave ends with two VMEM loads in flight right after a v_rcp_f32 (the bisect cut)
	v_mov_b32 v1, 0x77
	v_mov_b32 v0, 0
	global_store_b32 v0, v1, s[0:1]
	s_waitcnt_vscnt null, 0x0
	global_load_b32 v60, v0, s[0:1] offset:256
	global_load_b32 v63, v0, s[0:1] offset:260
	s_mov_b32 s29, 2.0
	v_rcp_f32 v65, s29
	s_endpgm
