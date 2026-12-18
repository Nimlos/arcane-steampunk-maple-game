//go:build darwin && !ios

package licpad

import (
	"bytes"
	"runtime"
	"time"
	"unsafe"

	"github.com/ebitengine/purego"
)

// Start begins reading once per game process and returns the receiver. Only
// the worker goroutine touches IOHID. The manager is opened nonexclusively, so
// the engine and other programs keep their own access, and nothing is written
// to the device.
func Start(log Logf) *Receiver {
	r := NewReceiver(log)
	go runHID(r, log)
	return r
}

func runHID(r *Receiver, log Logf) {
	runtime.LockOSThread()
	defer func() {
		if err := recover(); err != nil {
			r.Reset("HID unavailable")
			if log != nil {
				log("HID setup failed: %v", err)
			}
		}
	}()
	load := func(name string) uintptr {
		h, err := purego.Dlopen("/System/Library/Frameworks/"+name+".framework/"+name, purego.RTLD_LAZY)
		if err != nil {
			panic(err)
		}
		return h
	}
	cf, io := load("CoreFoundation"), load("IOKit")
	sym := func(name string) uintptr {
		p, err := purego.Dlsym(cf, name)
		if err != nil {
			panic(err)
		}
		return p
	}
	var str func(uintptr, string, uint32) uintptr
	var number func(uintptr, int, *int32) uintptr
	var dict func(uintptr, *uintptr, *uintptr, int, uintptr, uintptr) uintptr
	var loop func() uintptr
	var run func(uintptr, float64, bool) int32
	var release func(uintptr)
	var cstring func(uintptr, *byte, int, uint32) bool
	var getNum func(uintptr, int, *int32) bool
	for k, v := range map[string]any{
		"StringCreateWithCString": &str, "NumberCreate": &number, "DictionaryCreate": &dict,
		"RunLoopGetCurrent": &loop, "RunLoopRunInMode": &run, "Release": &release,
		"StringGetCString": &cstring, "NumberGetValue": &getNum,
	} {
		purego.RegisterLibFunc(v, cf, "CF"+k)
	}
	var create func(uintptr, uint32) uintptr
	var match func(uintptr, uintptr)
	var add, remove, schedule, unschedule func(uintptr, uintptr, uintptr)
	var open, closeManager func(uintptr, uint32) int32
	var prop func(uintptr, uintptr) uintptr
	var reports func(uintptr, *byte, int, uintptr, uintptr)
	for k, v := range map[string]any{
		"ManagerCreate": &create, "ManagerSetDeviceMatching": &match, "ManagerRegisterDeviceMatchingCallback": &add,
		"ManagerRegisterDeviceRemovalCallback": &remove, "ManagerClose": &closeManager,
		"DeviceRegisterInputReportCallback": &reports, "ManagerUnscheduleFromRunLoop": &unschedule, "ManagerScheduleWithRunLoop": &schedule, "ManagerOpen": &open,
		"DeviceGetProperty": &prop,
	} {
		purego.RegisterLibFunc(v, io, "IOHID"+k)
	}
	const utf = 0x08000100
	key := func(s string) uintptr { return str(0, s, utf) }
	// Generic Desktop (usage page 1) gamepad (usage 5).
	keys := []uintptr{key("DeviceUsagePage"), key("DeviceUsage")}
	p, u := int32(1), int32(5)
	vals := []uintptr{number(0, 3, &p), number(0, 3, &u)}
	filter := dict(0, &keys[0], &vals[0], 2, sym("kCFTypeDictionaryKeyCallBacks"), sym("kCFTypeDictionaryValueCallBacks"))
	manager := create(0, 0)
	if filter == 0 || manager == 0 {
		panic("manager/filter")
	}
	defer release(manager)
	match(manager, filter)
	release(filter)
	for _, k := range append(keys, vals...) {
		release(k)
	}
	product, vendor, pid, transport := key("Product"), key("VendorID"), key("ProductID"), key("Transport")
	for _, k := range []uintptr{product, vendor, pid, transport} {
		defer release(k)
	}
	num := func(d, k uintptr) int32 {
		n := int32(-1)
		if x := prop(d, k); x != 0 {
			getNum(x, 3, &n)
		}
		return n
	}
	text := func(d, k uintptr) string {
		var buf [256]byte
		if v := prop(d, k); v != 0 && cstring(v, &buf[0], len(buf), utf) {
			return string(bytes.TrimRight(buf[:], "\x00"))
		}
		return ""
	}

	// Run-loop callbacks are serialized on this thread. The report buffer is
	// pinned for as long as the manager lives.
	var buffer [4096]byte
	var pin runtime.Pinner
	pin.Pin(&buffer[0])
	defer pin.Unpin()
	reg := NewRegistry(r, log)
	callback := purego.NewCallback(func(token uintptr, rc int32, sender uintptr, _ uint32, id uint32, data *byte, n int) {
		if rc != 0 || data == nil || n <= 0 || n > len(buffer) {
			return
		}
		reg.Report(token, sender, rc, id, unsafe.Slice(data, n), time.Now())
	})
	reg.Subscribe = func(dev, generation uintptr) {
		reports(dev, &buffer[0], len(buffer), callback, generation)
	}
	add(manager, purego.NewCallback(func(_ uintptr, rc int32, _ uintptr, d uintptr) {
		if rc != 0 || d == 0 {
			return
		}
		reg.Add(d, text(d, product), text(d, transport), num(d, vendor), num(d, pid))
	}), 0)
	remove(manager, purego.NewCallback(func(_ uintptr, _ int32, _ uintptr, d uintptr) {
		reg.Remove(d)
	}), 0)

	var copyMemory func(*uintptr, uintptr, uintptr) uintptr
	purego.RegisterLibFunc(&copyMemory, purego.RTLD_DEFAULT, "memcpy")
	var mode uintptr
	copyMemory(&mode, sym("kCFRunLoopDefaultMode"), unsafe.Sizeof(mode))
	schedule(manager, loop(), mode)
	defer unschedule(manager, loop(), mode)
	if rc := open(manager, 0); rc != 0 { // 0: not exclusive
		if log != nil {
			log("HID open failed: %08x", uint32(rc))
		}
		r.Reset("HID open failed")
		return
	}
	defer closeManager(manager, 0)
	for {
		if state := run(mode, 0.25, false); state == 1 || state == 2 {
			r.Reset("HID stopped")
			return
		}
	}
}
