//go:build arm64 && !noasm && !sse && !avx
// +build arm64,!noasm,!sse,!avx

#include "textflag.h"

// The assembler of older versions of Go doesn't know these instructions. They work on 2 floats, and the operands are in Go's order:
// the destination is the last one. FSUB is d = n - m, FDIV is d = n / m, and FMLA is d += n * m.
#define FADD(m, n, d) WORD $(0x4E60D400 | (m)<<16 | (n)<<5 | (d))
#define FSUB(m, n, d) WORD $(0x4EE0D400 | (m)<<16 | (n)<<5 | (d))
#define FMUL(m, n, d) WORD $(0x6E60DC00 | (m)<<16 | (n)<<5 | (d))
#define FDIV(m, n, d) WORD $(0x6E60FC00 | (m)<<16 | (n)<<5 | (d))
#define FMLA(m, n, d) WORD $(0x4E60CC00 | (m)<<16 | (n)<<5 | (d))
#define FADDP(m, n, d) WORD $(0x6E60D400 | (m)<<16 | (n)<<5 | (d))
#define FSQRT(n, d) WORD $(0x6EE1F800 | (n)<<5 | (d))

// func addAsm(a, b []float64)
TEXT ·addAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	VLD1.P 64(R2), [V4.D2, V5.D2, V6.D2, V7.D2]
	FADD(4, 0, 0)
	FADD(5, 1, 1)
	FADD(6, 2, 2)
	FADD(7, 3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	VLD1.P 16(R2), [V4.D2]
	FADD(4, 0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMOVD.P 8(R2), F4
	FADDD F4, F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func subAsm(a, b []float64)
TEXT ·subAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	VLD1.P 64(R2), [V4.D2, V5.D2, V6.D2, V7.D2]
	FSUB(4, 0, 0)
	FSUB(5, 1, 1)
	FSUB(6, 2, 2)
	FSUB(7, 3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	VLD1.P 16(R2), [V4.D2]
	FSUB(4, 0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMOVD.P 8(R2), F4
	FSUBD F4, F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func mulAsm(a, b []float64)
TEXT ·mulAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	VLD1.P 64(R2), [V4.D2, V5.D2, V6.D2, V7.D2]
	FMUL(4, 0, 0)
	FMUL(5, 1, 1)
	FMUL(6, 2, 2)
	FMUL(7, 3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	VLD1.P 16(R2), [V4.D2]
	FMUL(4, 0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMOVD.P 8(R2), F4
	FMULD F4, F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func divAsm(a, b []float64)
TEXT ·divAsm(SB), NOSPLIT, $0-48
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	MOVD b_base+24(FP), R2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	VLD1.P 64(R2), [V4.D2, V5.D2, V6.D2, V7.D2]
	FDIV(4, 0, 0)
	FDIV(5, 1, 1)
	FDIV(6, 2, 2)
	FDIV(7, 3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	VLD1.P 16(R2), [V4.D2]
	FDIV(4, 0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMOVD.P 8(R2), F4
	FDIVD F4, F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func sqrtAsm(a []float64)
TEXT ·sqrtAsm(SB), NOSPLIT, $0-24
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	FSQRT(0, 0)
	FSQRT(1, 1)
	FSQRT(2, 2)
	FSQRT(3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	FSQRT(0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FSQRTD F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func invSqrtAsm(a []float64)
TEXT ·invSqrtAsm(SB), NOSPLIT, $0-24
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	FMOVD $1.0, F20
	VDUP V20.D[0], V20.D2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	FSQRT(0, 0)
	FDIV(0, 20, 0)
	FSQRT(1, 1)
	FDIV(1, 20, 1)
	FSQRT(2, 2)
	FDIV(2, 20, 2)
	FSQRT(3, 3)
	FDIV(3, 20, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	FSQRT(0, 0)
	FDIV(0, 20, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FSQRTD F0, F0
	FDIVD F0, F20, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func scaleAsm(a []float64, s float64)
TEXT ·scaleAsm(SB), NOSPLIT, $0-32
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	FMOVD s+24(FP), F20
	VDUP V20.D[0], V20.D2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	FMUL(20, 0, 0)
	FMUL(20, 1, 1)
	FMUL(20, 2, 2)
	FMUL(20, 3, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	FMUL(20, 0, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMULD F20, F0, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func incrScaleAsm(a []float64, s float64, incr []float64)
TEXT ·incrScaleAsm(SB), NOSPLIT, $0-56
	MOVD a_base+0(FP), R2
	MOVD a_len+8(FP), R1
	MOVD incr_base+32(FP), R0
	FMOVD s+24(FP), F20
	VDUP V20.D[0], V20.D2
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1 (R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	VLD1.P 64(R2), [V4.D2, V5.D2, V6.D2, V7.D2]
	FMLA(20, 4, 0)
	FMLA(20, 5, 1)
	FMLA(20, 6, 2)
	FMLA(20, 7, 3)
	VST1.P [V0.D2, V1.D2, V2.D2, V3.D2], 64(R0)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1 (R0), [V0.D2]
	VLD1.P 16(R2), [V4.D2]
	FMLA(20, 4, 0)
	VST1.P [V0.D2], 16(R0)
	SUBS $2, R1
	BGE  vectors

rest:
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD (R0), F0
	FMOVD.P 8(R2), F4
	FMADDD F20, F0, F4, F0
	FMOVD.P F0, 8(R0)
	SUBS $1, R1
	BNE  elements

done:
	RET

// func sum(a []float64) (retVal float64)
TEXT ·sum(SB), NOSPLIT, $0-32
	MOVD a_base+0(FP), R0
	MOVD a_len+8(FP), R1
	VEOR V16.B16, V16.B16, V16.B16
	VEOR V17.B16, V17.B16, V17.B16
	VEOR V18.B16, V18.B16, V18.B16
	VEOR V19.B16, V19.B16, V19.B16
	SUBS $8, R1
	BLT  tail

blocks:
	VLD1.P 64(R0), [V0.D2, V1.D2, V2.D2, V3.D2]
	FADD(0, 16, 16)
	FADD(1, 17, 17)
	FADD(2, 18, 18)
	FADD(3, 19, 19)
	SUBS $8, R1
	BGE  blocks

tail:
	ADDS $6, R1
	BLT  rest

vectors:
	VLD1.P 16(R0), [V0.D2]
	FADD(0, 16, 16)
	SUBS $2, R1
	BGE  vectors

rest:
	FADD(17, 16, 16)
	FADD(19, 18, 18)
	FADD(18, 16, 16)
	FADDP(16, 16, 16)
	ADDS $2, R1
	BEQ  done

elements:
	FMOVD.P 8(R0), F0
	FADDD F0, F16, F16
	SUBS $1, R1
	BNE  elements

done:
	FMOVD F16, retVal+24(FP)
	RET
