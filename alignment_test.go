package vecf64

import (
	"fmt"
	"math"
	"testing"
	"unsafe"
)

// aligned returns a slice of n elements that starts the given number of elements after a multiple of 64 bytes.
func aligned(n, offset int) []float64 {
	const size, line = int(unsafe.Sizeof(float64(0))), 64
	backing := make([]float64, n+offset+line/size)
	start := (line - int(uintptr(unsafe.Pointer(&backing[0])))%line) % line / size
	return backing[start+offset : start+offset+n : start+offset+n]
}

// Go aligns slices to the size of their elements, so vector instructions cannot expect more than that. The ones that do crash
// the program.
func TestAlignment(t *testing.T) {
	type operation struct {
		name string
		f    func(a, b []float64)
		want func(a, b float64) float64
	}
	operations := []operation{
		{"Add", Add, func(a, b float64) float64 { return a + b }},
		{"Sub", Sub, func(a, b float64) float64 { return a - b }},
		{"Mul", Mul, func(a, b float64) float64 { return a * b }},
		{"Div", Div, func(a, b float64) float64 { return a / b }},
		{"Sqrt", func(a, b []float64) { Sqrt(a) }, func(a, b float64) float64 { return math.Sqrt(a) }},
		{"InvSqrt", func(a, b []float64) { InvSqrt(a) }, func(a, b float64) float64 { return 1 / math.Sqrt(a) }},
	}
	const offsets = 64 / int(unsafe.Sizeof(float64(0)))
	const around = 8 // elements on each side, which must not change
	for _, op := range operations {
		for offsetA := 0; offsetA < offsets; offsetA++ {
			for offsetB := 0; offsetB < offsets; offsetB++ {
				for n := 0; n <= 70; n += 1 + n/8 {
					id := fmt.Sprintf("%v of %d elements at %d and %d", op.name, n, offsetA, offsetB)
					fullA, fullB := aligned(n+2*around, offsetA), aligned(n+2*around, offsetB)
					for i := range fullA {
						fullA[i], fullB[i] = float64(i+1), float64(2*i+3)
					}
					op.f(fullA[around:around+n], fullB[around:around+n])
					for i := range fullA {
						a, b := float64(i+1), float64(2*i+3)
						want := a
						if i >= around && i < around+n {
							want = op.want(a, b)
						}
						if math.Abs(float64(fullA[i])-want) > 1e-6*math.Abs(want) {
							t.Fatalf("%v: element %d: want %v, got %v", id, i, want, fullA[i])
						}
						if fullB[i] != float64(b) {
							t.Fatalf("%v: element %d of b changed", id, i)
						}
					}
				}
			}
		}
	}

	for offset := 0; offset < offsets; offset++ {
		for n := 0; n <= 70; n++ {
			a := aligned(n, offset)
			for i := range a {
				a[i] = float64(i + 1)
			}
			if got, want := Sum(a), float64(n*(n+1)/2); got != want {
				t.Fatalf("Sum of %d elements at %d: want %v, got %v", n, offset, want, got)
			}
		}
	}
}
