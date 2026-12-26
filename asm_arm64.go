//go:build arm64 && !noasm && !sse && !avx
// +build arm64,!noasm,!sse,!avx

package vecf64

// Add performs a̅ + b̅. a̅ will be clobbered
func Add(a, b []float64) {
	b = b[:len(a)]
	addAsm(a, b)
}

//go:noescape
func addAsm(a, b []float64)

// Sub performs a̅ - b̅. a̅ will be clobbered
func Sub(a, b []float64) {
	b = b[:len(a)]
	subAsm(a, b)
}

//go:noescape
func subAsm(a, b []float64)

// Mul performs a̅ × b̅. a̅ will be clobbered
func Mul(a, b []float64) {
	b = b[:len(a)]
	mulAsm(a, b)
}

//go:noescape
func mulAsm(a, b []float64)

// Div performs a̅ ÷ b̅. a̅ will be clobbered. The result of a division by zero is ±Inf, or NaN for 0 ÷ 0
func Div(a, b []float64) {
	b = b[:len(a)]
	divAsm(a, b)
}

//go:noescape
func divAsm(a, b []float64)

// Sqrt performs √a̅ elementwise. a̅ will be clobbered
func Sqrt(a []float64) { sqrtAsm(a) }

//go:noescape
func sqrtAsm(a []float64)

// InvSqrt performs 1/√a̅ elementwise. a̅ will be clobbered
func InvSqrt(a []float64) { invSqrtAsm(a) }

//go:noescape
func invSqrtAsm(a []float64)

// Sum sums a slice of float64 and returns a float64
func Sum(a []float64) float64 { return sum(a) }

//go:noescape
func sum(a []float64) (retVal float64)

//go:noescape
func scaleAsm(a []float64, s float64)

func scale(a []float64, s float64) { scaleAsm(a, s) }

//go:noescape
func incrScaleAsm(a []float64, s float64, incr []float64)

func incrScale(a []float64, s float64, incr []float64) { incrScaleAsm(a, s, incr) }
