package sim

// The reach paid for on launch survives through closure, even when the
// player moves into melee range. A pair still earns a single dividend.
func (k *Machinist) dividend(w *World, s *SnapTrial) int {
	if !k.Full || s.Close == nil || s.reach != snapFar || len(s.Close.Hits) == 0 {
		return 0
	}
	refund := max(0, min(k.Tuning.Refund, w.Body.MaxMP-w.Player.MP))
	w.Player.MP += refund
	return refund
}
