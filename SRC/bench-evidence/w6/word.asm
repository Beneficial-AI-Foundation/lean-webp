000000000011c674 <lp_lean_x2dwebp_LeanWebP_Fast_CrossColor_inverse>:
  11c674:	13001c08 	sxtb	w8, w0
  11c678:	13083c29 	sbfx	w9, w1, #8, #8
  11c67c:	13083c0a 	sbfx	w10, w0, #8, #8
  11c680:	1b087d28 	mul	w8, w9, w8
  11c684:	1b0a7d29 	mul	w9, w9, w10
  11c688:	13105c0a 	sbfx	w10, w0, #16, #8
  11c68c:	12089c20 	and	w0, w1, #0xff00ff00
  11c690:	53057d08 	lsr	w8, w8, #5
  11c694:	0b491429 	add	w9, w1, w9, lsr #5
  11c698:	0b414108 	add	w8, w8, w1, lsr #16
  11c69c:	12001d0b 	and	w11, w8, #0xff
  11c6a0:	33101d00 	bfi	w0, w8, #16, #8
  11c6a4:	13001d6b 	sxtb	w11, w11
  11c6a8:	1b0a7d6a 	mul	w10, w11, w10
  11c6ac:	0b4a1529 	add	w9, w9, w10, lsr #5
  11c6b0:	33001d20 	bfxil	w0, w9, #0, #8
  11c6b4:	d65f03c0 	ret
