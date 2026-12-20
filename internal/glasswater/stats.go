package glasswater

import "time"

// StatWindow is how many frames a Stats averages over.
const StatWindow = 120

// Stats keeps the draw time and heap allocations of the last StatWindow
// frames drawn at one camera position, so a window is one camera sample.
type Stats struct {
	camX   int
	times  [StatWindow]time.Duration
	allocs [StatWindow]uint64
	n      int
}

// Add records one frame drawn at camera X camX. A new camera position starts
// the window over.
func (s *Stats) Add(camX int, d time.Duration, allocs uint64) {
	if camX != s.camX {
		s.camX, s.n = camX, 0
	}
	i := s.n % StatWindow
	s.times[i], s.allocs[i] = d, allocs
	s.n++
}

// Due reports whether the last frame completed a window.
func (s *Stats) Due() bool { return s.n > 0 && s.n%StatWindow == 0 }

// CamX is the camera position of the window.
func (s *Stats) CamX() int { return s.camX }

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
