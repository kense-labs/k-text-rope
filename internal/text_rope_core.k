namespace text_rope_core;
import std;

fn flatten_chunks(buf: const u8[:], lens: i64[16], n_chunks: i64, chunk_cap: i64, out: u8[>..]&) {
    for c in n_chunks {
        let base = c * chunk_cap;
        for i in lens[c] {
            out.push(buf[base + i]);
        }
    }
}

fn splice_flat(src: const u8[:], pos: i64, del_len: i64, ins: const u8[:], out: u8[>..]&) {
    for i in pos { out.push(src[i]); }
    for i in ins.len { out.push(ins[i]); }
    let tail = pos + del_len;
    for i in tail..src.len { out.push(src[i]); }
}
