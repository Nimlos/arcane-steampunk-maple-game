package expedition

// Discovery belongs to one traveller for the lifetime of a run. Keep the
// direction of each crossing so using a door doesn't reveal a secret return
// entrance. The Caelbridge route has one exit per destination in each room.
type Discovery struct {
	Visited   map[string]bool
	Vein      bool
	crossings map[[2]string]bool
}

// UsedExit is directional. The return entrance can still be a secret.
func (d Discovery) UsedExit(from, to string) bool {
	return d.crossings[[2]string{from, to}]
}

// Travelled reports a regional connection, regardless of direction.
func (d Discovery) Travelled(a, b string) bool {
	return d.UsedExit(a, b) || d.UsedExit(b, a)
}

// Each station occupies its own room. Arrival there discovers it, including
// at a practice start. The ferry cabin itself is not a station.
func (s *Session) StationDiscovered(id string) bool {
	m := s.maps[id]
	return m != nil && m.Station && s.Visited[id]
}

// Hidden reports a secret location this character has yet to find.
func (s *Session) Hidden(id string) bool {
	m := s.maps[id]
	return m != nil && m.Secret && !s.Visited[id]
}

// VisibleExit checks discovery from any visited room, independent of docking.
// A secret door is found by using it. An ordinary entrance to a hidden
// location stays unmarked until the traveller has been there.
func (s *Session) VisibleExit(from string, e Exit) bool {
	if e.Secret {
		return s.UsedExit(from, e.To)
	}
	return !s.Hidden(e.To)
}
