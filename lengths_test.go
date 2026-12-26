package vecf64

import (
	"math"
	"testing"
)

// All lengths have the same results as simple loops, and elements after the end don't change.
func TestAllLengths(t *testing.T) {
	const s = 1.5
	for n := 0; n < 70; n++ {
		x, y := make([]float64, n+2), make([]float64, n+2)
		for i := range x {
			x[i], y[i] = float64(i%11)+0.25, float64(i%7)-2.5
		}
		ops := map[string]struct {
			do   func(a []float64)
			want func(a, b float64) float64
		}{
			"Add":       {func(a []float64) { Add(a, y[:n]) }, func(a, b float64) float64 { return a + b }},
			"Sub":       {func(a []float64) { Sub(a, y[:n]) }, func(a, b float64) float64 { return a - b }},
			"Mul":       {func(a []float64) { Mul(a, y[:n]) }, func(a, b float64) float64 { return a * b }},
			"Div":       {func(a []float64) { Div(a, y[:n]) }, func(a, b float64) float64 { return a / b }},
			"Sqrt":      {func(a []float64) { Sqrt(a) }, func(a, b float64) float64 { return math.Sqrt(a) }},
			"InvSqrt":   {func(a []float64) { InvSqrt(a) }, func(a, b float64) float64 { return 1 / math.Sqrt(a) }},
			"Scale":     {func(a []float64) { Scale(a, s) }, func(a, b float64) float64 { return a * s }},
			"IncrScale": {func(a []float64) { IncrScale(y[:n], s, a) }, func(a, b float64) float64 { return a + b*s }},
		}
		for name, op := range ops {
			a := append([]float64(nil), x...)
			op.do(a[:n:n])
			for i := range a {
				want := float64(x[i])
				if i < n {
					want = op.want(want, float64(y[i]))
				}
				if math.Abs(float64(a[i])-want) > 1e-5 {
					t.Fatalf("%s of %d elements: element %d is %v instead of %v", name, n, i, a[i], want)
				}
			}
		}

		var want float64
		for _, v := range x[:n] {
			want += float64(v)
		}
		if got := Sum(x[:n]); math.Abs(float64(got)-want) > 1e-4 {
			t.Fatalf("Sum of %d elements: want %v, got %v", n, want, got)
		}
	}
}
