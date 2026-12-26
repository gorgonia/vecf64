//go:build !arm64 || noasm || sse || avx
// +build !arm64 noasm sse avx

package vecf64

func scale(a []float64, s float64) {
	for i, v := range a {
		a[i] = v * s
	}
}

func incrScale(a []float64, s float64, incr []float64) {
	incr = incr[:len(a)]
	for i, v := range a {
		incr[i] += v * s
	}
}
