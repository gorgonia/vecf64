// +build sse
// +build amd64

#include "textflag.h"

// func mulAsm(a, b []float64)
TEXT ·mulAsm(SB), NOSPLIT, $0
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
	MULPD  X0, X1
	MOVUPD X1, (SI)

	MOVUPD 16(SI), X2
	MOVUPD 16(DI), X3
	MULPD  X2, X3
	MOVUPD X3, 16(SI)

	MOVUPD 32(SI), X4
	MOVUPD 32(DI), X5
	MULPD  X4, X5
	MOVUPD X5, 32(SI)

	MOVUPD 48(SI), X6
	MOVUPD 48(DI), X7
	MULPD  X6, X7
	MOVUPD X7, 48(SI)

	// update pointers. 4 registers, 2 elements at once, each element is 8 bytes
	ADDQ $64, SI
	ADDQ $64, DI

	// len(a) is now 4*2 elements less
	SUBQ $8, AX
	JGE  loop

remainder:
	ADDQ $8, AX
	JE   done

remainderloop:
	MOVSD (SI), X0
	MOVSD (DI), X1
	MULSD X0, X1
	MOVSD X1, (SI)

	// update pointer to the top of the data
	ADDQ $8, SI
	ADDQ $8, DI

	DECQ AX
	JNE  remainderloop

done:
	RET
