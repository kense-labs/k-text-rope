namespace text_rope;
import std;
import .internal.text_rope_core;

struct Rope {
    chunk_cap:  i64     = 16,
    max_chunks: i64     = 16,
    n_chunks:   i64     = 0,
    total_len:  i64     = 0,
    lens:       i64[16] = [0; 16],
    storage:    u8[256] = [0; 256],
}

inline fn rope_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid splice range"; }
    return "rope capacity exceeded";
}

inline fn materialize(r: Rope, out: u8[>..]&) {
    text_rope_core::flatten_chunks(r.storage[..], r.lens, r.n_chunks, r.chunk_cap, out);
}

inline fn splice_text(r: Rope&, pos: i64, del_len: i64, ins: const u8[:]) -> i64 {
    let cur_len = r.total_len;
    if r.chunk_cap < 1 || r.chunk_cap > 16 || r.max_chunks < 1 || r.max_chunks > 16 {
        return 1;
    }
    if pos < 0 || del_len < 0 || pos + del_len > cur_len {
        return 1;
    }
    let next_len = cur_len - del_len + ins.len;
    if next_len > r.chunk_cap * r.max_chunks {
        return 2;
    }
    var flat: u8[>..] = [];
    text_rope_core::flatten_chunks(r.storage[..], r.lens, r.n_chunks, r.chunk_cap, flat);
    var merged: u8[>..] = [];
    text_rope_core::splice_flat(flat[..], pos, del_len, ins, merged);
    // Repack into balanced chunks of size <= chunk_cap
    var nc: i64 = 0;
    var p:  i64 = 0;
    while p < merged.len {
        let rem = merged.len - p;
        let take = if rem < r.chunk_cap { rem } else { r.chunk_cap };
        let base = nc * r.chunk_cap;
        for i in take {
            r.storage[(base + i) & 255] = text_rope_core::_k_at(merged[..], p + i);
        }
        r.lens[(nc) & 15] = take;
        nc += 1;
        p += take;
    }
    r.n_chunks = nc;
    r.total_len = merged.len;
    return 0;
}
