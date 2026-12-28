// +build sse
// +build amd64

#include "textflag.h"

// func divAsm(a, b []float64)
TEXT ·divAsm(SB), NOSPLIT, $0
	MOVQ a_data+0(FP), SI
	MOVQ b_data+24(FP), DI // use destination index register for this

	MOVQ a_len+8(FP), AX  // len(a) into AX

	// check if there are at least 8 elements
	SUBQ $8, AX
	JL   remainder

loop:

	// a[0]
	MOVUPD (SI), X0
	MOVUPD (DI), X1
	DIVPD  X1, X0
	MOVUPD X0, (SI)

	MOVUPD 16(SI), X2
	MOVUPD 16(DI), X3
	DIVPD  X3, X2
	MOVUPD X2, 16(SI)

	MOVUPD 32(SI), X4
	MOVUPD 32(DI), X5
	DIVPD  X5, X4
	MOVUPD X4, 32(SI)

	MOVUPD 48(SI), X6
	MOVUPD 48(DI), X7
	DIVPD  X7, X6
	MOVUPD X6, 48(SI)

	// update pointers. 4 registers, 2 elements each, 8 bytes per element
	ADDQ $64, SI
	ADDQ $64, DI

	// len(a) is now 4*2 elements less
	SUBQ $8, AX
	JGE  loop

remainder:
	ADDQ $8, AX
	JE   done

remainderloop:

	// copy into the appropriate registers
	MOVSD (SI), X0
	MOVSD (DI), X1
	DIVSD X1, X0

	// save it back
	MOVSD X0, (SI)

	// update pointer to the top of the data
	ADDQ $8, SI
	ADDQ $8, DI

	DECQ AX
	JNE  remainderloop

done:
	RET
