// two trans ops (v_sqrt, v_rcp from SGPR) back to back, then the wave ends: as the GravityMark bisect cut
	v_cvt_f32_u32 v31, v0
	v_mov_b32 v1, 0x77
	v_lshlrev_b32 v2, 2, v0
	global_store_b32 v2, v1, s[0:1]
	s_mov_b32 s29, 2.0
	v_sqrt_f32 v64, v31
	s_mov_b64 s[54:55], exec
	v_rcp_f32 v65, s29
	s_endpgm
