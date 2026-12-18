package glasswater

import "time"

// StatWindow is how many frames a Stats averages over.
const StatWindow = 120

// Stats keeps the draw time and heap allocations of the last StatWindow
// frames.
type Stats struct {
	times  [StatWindow]time.Duration
	allocs [StatWindow]uint64
	n      int
}

// Add records one frame.
func (s *Stats) Add(d time.Duration, allocs uint64) {
	i := s.n % StatWindow
	s.times[i], s.allocs[i] = d, allocs
	s.n++
}

// Full reports whether a whole window has been recorded.
func (s *Stats) Full() bool { return s.n >= StatWindow }

// Summary is the window's average and worst draw time and average
// allocations per frame.
func (s *Stats) Summary() (avg, worst time.Duration, allocs float64, frames int) {
	frames = min(s.n, StatWindow)
	if frames == 0 {
		return
	}
	var sum time.Duration
	var total uint64
	for i := range frames {
		sum += s.times[i]
		worst = max(worst, s.times[i])
		total += s.allocs[i]
	}
	return sum / time.Duration(frames), worst, float64(total) / float64(frames), frames
}
