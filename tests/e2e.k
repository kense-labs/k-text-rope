import std;
import text_rope from "..";

fn main() {
    var r = text_rope::Rope { chunk_cap: 4, max_chunks: 4, .. };
    // 01: insert and mid-splice across chunk boundaries
    assert(text_rope::splice_text(r, 0, 0, "hello world") == 0 && r.n_chunks == 3);
    assert(text_rope::splice_text(r, 5, 6, "-kense") == 0);
    var out: u8[>..] = [];
    text_rope::materialize(r, out);
    assert(out[..] == "hello-kense" && r.total_len == 11);

    // 02: out of bounds splice rejected without mutation
    let rc_bad = text_rope::splice_text(r, 9, 5, "x");
    assert(rc_bad == 1 && text_rope::rope_diagnostic(rc_bad) == "invalid splice range");
    var out2: u8[>..] = [];
    text_rope::materialize(r, out2);
    assert(out2[..] == "hello-kense");

    // 03: delete all back to empty
    assert(text_rope::splice_text(r, 0, 11, "") == 0 && r.total_len == 0 && r.n_chunks == 0);

    // 04: invalid config & capacity exceeded
    var bad_r = text_rope::Rope { chunk_cap: 0, max_chunks: 4, .. };
    assert(text_rope::splice_text(bad_r, 0, 0, "a") == 1);
    var tiny_r = text_rope::Rope { chunk_cap: 4, max_chunks: 1, .. };
    let rc_cap = text_rope::splice_text(tiny_r, 0, 0, "12345");
    assert(rc_cap == 2 && text_rope::rope_diagnostic(rc_cap) == "rope capacity exceeded");
    assert(text_rope::rope_diagnostic(0) == "ok");
    print("E2E OK");
}
