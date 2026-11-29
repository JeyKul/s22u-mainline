// image_sample_lz_o 2D (texel offset): Xclipse probe
	s_lshr_b64 s[8:9], s[0:1], 8
	s_or_b32 s9, s9, 0xc1400000
	s_mov_b32 s10, 0x0001c001
	s_mov_b32 s11, 0x90000204
	s_mov_b32 s12, 0
	s_mov_b32 s13, 0x00400000
	s_mov_b32 s14, 0
	s_mov_b32 s15, 0
	s_mov_b32 s16, 0
	s_mov_b32 s17, 0
	s_mov_b32 s18, 0
	s_mov_b32 s19, 0
	v_mov_b32 v5, 0.5
	v_mov_b32 v6, 0.5
	v_mov_b32 v7, 0.5
	v_mov_b32 v5, 0
	image_sample_lz_o v4, v[5:7], s[8:15], s[16:19] dmask:0x1 dim:SQ_RSRC_IMG_2D
	s_waitcnt vmcnt(0)
	v_mov_b32 v1, 0x1000
	global_store_b32 v1, v4, s[0:1]
	s_endpgm
