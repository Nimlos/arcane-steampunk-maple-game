// Command verify checks the executable format of each desktop candidate.
package main

import (
	"bytes"
	"crypto/sha256"
	"debug/macho"
	"debug/pe"
	"encoding/binary"
	"fmt"
	"log"
	"os"
	"strings"

	"arcanesteampunk/internal/macbuild"
)

func verify(target, path string) error {
	if arch, ok := strings.CutPrefix(target, "darwin-"); ok {
		if err := macbuild.Verify(path, arch); err != nil || arch != "arm64" {
			return err
		}
		return checkSignature(path)
	}
	if target != "windows-amd64" {
		return fmt.Errorf("unknown target %q", target)
	}
	f, err := pe.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	h, ok := f.OptionalHeader.(*pe.OptionalHeader64)
	if !ok || f.Machine != pe.IMAGE_FILE_MACHINE_AMD64 || h.Subsystem != pe.IMAGE_SUBSYSTEM_WINDOWS_GUI || f.Characteristics&pe.IMAGE_FILE_EXECUTABLE_IMAGE == 0 || f.Characteristics&pe.IMAGE_FILE_DLL != 0 {
		return fmt.Errorf("%s is not a Windows x64 GUI executable", path)
	}
	return nil
}

// Go's Darwin arm64 linker emits a single ad-hoc CodeDirectory with
// SHA-256 slots for each 4 KiB page. Check the flags and signed bytes,
// including the partial final page, before accepting the archive.
func checkSignature(path string) error {
	data, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	f, err := macho.NewFile(bytes.NewReader(data))
	if err != nil {
		return err
	}
	defer f.Close()
	for _, load := range f.Loads {
		raw := load.Raw()
		const lcCodeSignature = 0x1d
		if len(raw) < 16 || f.ByteOrder.Uint32(raw) != lcCodeSignature {
			continue
		}
		offset, size := int(f.ByteOrder.Uint32(raw[8:])), int(f.ByteOrder.Uint32(raw[12:]))
		if offset <= 0 || size < 60 || offset+size != len(data) {
			break
		}
		sig := data[offset:]
		u := func(b []byte) int { return int(binary.BigEndian.Uint32(b)) }
		if u(sig) != 0xfade0cc0 || u(sig[4:]) != size || u(sig[8:]) != 1 ||
			u(sig[12:]) != 0 || u(sig[16:]) != 20 {
			break
		}
		cd := sig[20:]
		const page = 4096
		start, count := u(cd[16:]), u(cd[28:])
		if u(cd) != 0xfade0c02 || u(cd[4:]) != len(cd) || u(cd[12:])&2 == 0 ||
			u(cd[32:]) != offset || cd[36] != sha256.Size || cd[37] != 2 || cd[39] != 12 ||
			count != (offset+page-1)/page || start < 40 || start+count*sha256.Size != len(cd) {
			break
		}
		for i := range count {
			digest := sha256.Sum256(data[i*page : min(offset, (i+1)*page)])
			if !bytes.Equal(cd[start:start+sha256.Size], digest[:]) {
				return fmt.Errorf("invalid signature on page %d", i)
			}
			start += sha256.Size
		}
		return nil
	}
	return fmt.Errorf("invalid arm64 ad-hoc signature")
}

func main() {
	if len(os.Args) != 3 {
		log.Fatal("usage: verify target path")
	}
	if err := verify(os.Args[1], os.Args[2]); err != nil {
		log.Fatal(err)
	}
}
