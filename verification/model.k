import std;
import text_rope from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let init:     const u8[:] = "abcdef";
    let ins_pool: const u8[:] = "XY";
    for pos in -1..8 {
        for del in 0..4 {
            for ins_n in 0..3 {
                var r = text_rope::Rope { chunk_cap: 3, max_chunks: 3, .. };
                let _ = text_rope::splice_text(r, 0, 0, init);
                let in_bounds = pos >= 0 && pos + del <= 6;
                let fits = (6 - del + ins_n) <= 9;
                let want = in_bounds && fits;
                let rc = text_rope::splice_text(r, pos, del, ins_pool[0..ins_n]);
                var got: u8[>..] = [];
                text_rope::materialize(r, got);
                var ok = true;
                if want {
                    var ref_out: u8[>..] = [];
                    ref_out.append(init[0..pos]);
                    ref_out.append(ins_pool[0..ins_n]);
                    ref_out.append(init[pos + del..6]);
                    if rc != 0 || got[..] != ref_out[..] || r.total_len != ref_out.len { ok = false; }
                } else {
                    if rc == 0 || got[..] != init || r.total_len != 6 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
