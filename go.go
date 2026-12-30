//go:build !avx && !sse && (!arm64 || noasm)
// +build !avx
// +build !sse
// +build !arm64 noasm

package vecf64

import "math"

// Add performs a̅ + b̅. a̅ will be clobbered
func Add(a, b []float64) {
	b = b[:len(a)]
	for i, v := range a {
		a[i] = v + b[i]
	}
}

// Sub performs a̅ - b̅. a̅ will be clobbered
func Sub(a, b []float64) {
	b = b[:len(a)]
	for i, v := range a {
		a[i] = v - b[i]
	}
}

// Mul performs a̅ × b̅. a̅ will be clobbered
func Mul(a, b []float64) {
	b = b[:len(a)]
	for i, v := range a {
		a[i] = v * b[i]
	}
}

// Div performs a̅ ÷ b̅. a̅ will be clobbered. The result of a division by zero is ±Inf, or NaN for 0 ÷ 0
func Div(a, b []float64) {
	b = b[:len(a)]
	for i, v := range a {
		a[i] = v / b[i]
	}
}

// Sqrt performs √a̅ elementwise. a̅ will be clobbered
func Sqrt(a []float64) {
	for i, v := range a {
		a[i] = math.Sqrt(v)
	}
}

// InvSqrt performs 1/√a̅ elementwise. a̅ will be clobbered
func InvSqrt(a []float64) {
	for i, v := range a {
		a[i] = float64(1) / math.Sqrt(v)
	}
}

// Sum sums a slice of float64 and returns a float64
func Sum(a []float64) float64 {
	// The processor can add to several sums at the same time
	var s0, s1, s2, s3, s4, s5, s6, s7 float64
	for ; len(a) >= 8; a = a[8:] {
		s0 += a[0]
		s1 += a[1]
		s2 += a[2]
		s3 += a[3]
		s4 += a[4]
		s5 += a[5]
		s6 += a[6]
		s7 += a[7]
	}
	for _, v := range a {
		s0 += v
	}
	return (s0 + s1 + s2 + s3) + (s4 + s5 + s6 + s7)
}
