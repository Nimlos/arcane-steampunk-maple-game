package settings

// Pointer events use the same draft, dialogs and leave destinations as Step.
// The caller advances the clock only once, before dispatching a click.
func (s *Session) Click(b Buttons) Dest { return s.action(b, 0) }

func (s *Session) SelectCategory(index int) {
	if s.modal.Kind != ModalNone || index < 0 || index >= len(s.M.cats) {
		return
	}
	s.cat = index
	s.level = LevelCategory
	s.syncFocus()
	s.enter(0)
}

func (s *Session) SelectRow(id string) bool {
	if s.modal.Kind != ModalNone {
		return false
	}
	for _, r := range s.rows() {
		if r.ID == id {
			s.level = LevelRow
			s.M.Focus = id
			s.remember()
			return s.unavail[id] == ""
		}
	}
	return false
}

func (s *Session) AdjustRow(delta int) {
	if s.level == LevelRow && s.modal.Kind == ModalNone && len(s.rows()) > 0 {
		direction := dirRight
		if delta < 0 {
			direction = dirLeft
		}
		s.adjust(s.rows()[s.rowIndex()], direction, true)
	}
}

func (s *Session) ChooseOption(i int) Dest {
	if i < 0 || i >= len(s.modal.Options) {
		return DestNone
	}
	s.modal.Selected = i
	return s.Click(A)
}

func (s *Session) ClickApply() Dest {
	if s.modal.Kind == ModalNone && s.M.Dirty() {
		s.err = s.M.Apply()
	}
	return DestNone
}
