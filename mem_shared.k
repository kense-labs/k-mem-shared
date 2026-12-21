namespace mem_shared;

import std;
import .internal.mem_shared_core;

struct SharedSegment {
    size:          i64  = 64,
    readers:       i64  = 0,
    writer_active: bool = false,
}

struct BorrowView {
    ok:       bool = false,
    rc:       i64  = 0,
    offset:   i64  = 0,
    len:      i64  = 0,
    writable: bool = false,
}

inline fn shared_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "borrow range out of bounds"; }
    return "aliasing conflict on shared memory segment";
}

inline fn borrow_range(s: SharedSegment&, offset: i64, len: i64, writable: bool) -> BorrowView {
    if !mem_shared_core::range_fits(s.size, offset, len) {
        return BorrowView { ok: false, rc: 1, .. };
    }
    if writable && (s.readers > 0 || s.writer_active) {
        return BorrowView { ok: false, rc: 2, .. };
    }
    if !writable && s.writer_active {
        return BorrowView { ok: false, rc: 2, .. };
    }
    if writable {
        s.writer_active = true;
    } else {
        s.readers += 1;
    }
    return BorrowView { ok: true, rc: 0, offset: offset, len: len, writable: writable };
}

inline fn release_view(s: SharedSegment&, v: BorrowView) -> i64 {
    if !v.ok { return 1; }
    if v.writable {
        if !s.writer_active { return 2; }
        s.writer_active = false;
    } else {
        if s.readers <= 0 { return 2; }
        s.readers -= 1;
    }
    return 0;
}
