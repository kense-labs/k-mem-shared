import std;
import mem_shared from "..";

fn main() {
    var seg = mem_shared::SharedSegment { size: 64, .. };
    let r1 = mem_shared::borrow_range(seg, 0, 32, false);
    let r2 = mem_shared::borrow_range(seg, 16, 16, false);
    assert(r1.ok && r2.ok && seg.readers == 2);

    let w_fail = mem_shared::borrow_range(seg, 0, 8, true);
    assert(!w_fail.ok && w_fail.rc == 2);
    assert(mem_shared::shared_diagnostic(w_fail.rc) == "aliasing conflict on shared memory segment");

    assert(mem_shared::release_view(seg, r1) == 0 && mem_shared::release_view(seg, r2) == 0);
    let w_ok = mem_shared::borrow_range(seg, 0, 64, true);
    assert(w_ok.ok && seg.writer_active);
    let oob = mem_shared::borrow_range(seg, 60, 16, false);
    assert(!oob.ok && oob.rc == 1);
    let r_conflict = mem_shared::borrow_range(seg, 0, 8, false);
    assert(!r_conflict.ok && r_conflict.rc == 2);
    assert(mem_shared::release_view(seg, w_ok) == 0 && !seg.writer_active);
    print("E2E OK");
}
