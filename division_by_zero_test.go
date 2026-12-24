package vecf64

import (
	"math"
	"testing"
)

// Divisions by zero have the same result with and without the assembly.
func TestDivisionByZero(t *testing.T) {
	inf, negZero := math.Inf(1), math.Copysign(0, -1)
	cases := []struct{ a, b, want float64 }{
		{1, 0, inf}, {-1, 0, -inf}, {1, negZero, -inf}, {-1, negZero, inf}, {inf, 0, inf}, {-inf, 0, -inf},
		{0, 0, math.NaN()}, {0, negZero, math.NaN()}, {math.NaN(), 0, math.NaN()}, {6, 2, 3},
	}
	same := func(got float64, want float64) bool {
		return float64(got) == want || got != got && want != want
	}
	for _, n := range []int{1, 7, 40} { // the assembly divides many numbers at once, and the rest one by one
		for _, c := range cases {
			a, b, incr := make([]float64, n), make([]float64, n), make([]float64, n)
			for i := range a {
				a[i], b[i], incr[i] = float64(c.a), float64(c.b), 10
			}
			IncrDiv(a, b, incr)
			Div(a, b)
			for i := range a {
				if !same(a[i], c.want) {
					t.Errorf("Div: element %d of %d: %v ÷ %v: want %v, got %v", i, n, c.a, c.b, c.want, a[i])
				}
				if !same(incr[i], 10+c.want) {
					t.Errorf("IncrDiv: element %d of %d: 10 + %v ÷ %v: want %v, got %v", i, n, c.a, c.b, 10+c.want, incr[i])
				}
			}
		}
	}

	// the result is added to the increment, so infinities with different signs result in NaN
	incr := []float64{float64(-inf)}
	if IncrDiv([]float64{1}, []float64{0}, incr); incr[0] == incr[0] {
		t.Errorf("IncrDiv: -Inf + 1 ÷ 0: want NaN, got %v", incr[0])
	}
}
