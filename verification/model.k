import std;
import mem_shared from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for rdr in 0..3 {
        for wr in 0..2 {
            if rdr > 0 && wr == 1 { continue; }
            for want_w in 0..2 {
                for len_i in 0..3 {
                    let ln = if len_i == 0 { 0 } else if len_i == 1 { 16 } else { 80 };
                    var seg = mem_shared::SharedSegment { size: 64, readers: rdr, writer_active: wr == 1 };
                    let w = want_w == 1;
                    let exp = ln > 0 && ln <= 64 && (if w { rdr == 0 && wr == 0 } else { wr == 0 });
                    let res = mem_shared::borrow_range(seg, 0, ln, w);
                    let post = if exp {
                        res.rc == 0 && (if w { seg.writer_active } else { seg.readers == rdr + 1 }) && mem_shared::release_view(seg, res) == 0
                    } else {
                        res.rc > 0 && seg.readers == rdr && seg.writer_active == (wr == 1)
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
