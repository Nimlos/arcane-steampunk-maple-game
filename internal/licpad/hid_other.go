//go:build !darwin || ios

package licpad

// Start returns nil: only macOS has a native reader.
func Start(Logf) *Receiver { return nil }
