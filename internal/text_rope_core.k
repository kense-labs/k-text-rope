namespace text_rope_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn flatten_chunks(buf: const u8[:], lens: const i64[16]&, n_chunks: i64, chunk_cap: i64, out: u8[>..]&) {
    for c in n_chunks {
        let base = c * chunk_cap;
        for i in lens[(c) & 15] {
            out.push(_k_at(buf[..], base + i));
        }
    }
}

inline fn splice_flat(src: const u8[:], pos: i64, del_len: i64, ins: const u8[:], out: u8[>..]&) {
    for i in pos { out.push(_k_at(src[..], i)); }
    for i in ins.len { out.push(ins[i]); }
    let tail = pos + del_len;
    for i in tail..src.len { out.push(src[i]); }
}
