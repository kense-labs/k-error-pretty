namespace error_pretty;
import std;
// A chain is stored root first. Cause points to an earlier frame or -1.
// Zero line and column mean that the source position is unavailable.
struct Frame { code: i64, message: u8[..255], file: u8[..127] = "", line: i64 = 0, column: i64 = 0, cause: i64 = -1 }
const HEX: u8[16] = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'];
inline fn validate(frames: const Frame[:]) -> i64 {
    for i in frames.len { let f = frames[i];
        if f.code == 0 || f.message.len == 0 || f.line < 0 || f.column < 0 || (f.line == 0 && f.column != 0) { return 1; }
        if f.cause < -1 || f.cause >= i { return 2; }
    }
    return 0;
}
inline fn root_index(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return -1; }
    while frames[pos].cause != -1 { let next = frames[pos].cause; if next < 0 || next >= pos { return -1; } pos = next; }
    return pos;
}
inline fn pretty_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 3 { return "unknown frame"; } if rc == 4 { return "output limit"; } return "invalid chain"; }
inline fn literal(s: const u8[:], out: u8[>..]&) {
    for c in s {
        if c < 32 || c == 127 { out.append("\\x"); out.push(HEX[((c as i64) >> 4) & 15]); out.push(HEX[(c as i64) & 15]); }
        else if c == 92 { out.append("\\\\"); } else { out.push(c); }
    }
}
inline fn escaped_len(s: const u8[:]) -> i64 {
    var n: i64 = 0;
    for c in s {
        if c < 32 || c == 127 { n += 4; }
        else if c == 92 { n += 2; }
        else { n += 1; }
    }
    return n;
}
inline fn chain_len(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return 0; }
    var d: i64 = 1;
    while frames[pos].cause != -1 {
        let next = frames[pos].cause;
        if next < 0 || next >= pos { return 0; }
        pos = next;
        d += 1;
    }
    return d;
}
inline fn render_frame(f: Frame&, out: u8[>..]&) -> bool {
    if f.code == 0 || f.message.len == 0 { return false; }
    format(out, "[", f.code, "] ");
    literal(f.message[..], out);
    if f.file.len > 0 || f.line > 0 {
        out.append(" @ ");
        if f.file.len == 0 { out.push(63); } else { literal(f.file[..], out); }
        if f.line > 0 { format(out, ":", f.line); if f.column > 0 { format(out, ":", f.column); } }
    }
    return true;
}
// One physical line per frame. The byte budget includes existing output.
inline fn render_lines(frames: const Frame[:], at: i64, limit: i64, out: u8[>..]&) -> i64 {
    let rc = validate(frames); if rc != 0 { return rc; } if root_index(frames, at) < 0 { return 3; }
    if out.len > limit { return 4; }
    let saved = out.len;
    var index = at;
    while index >= 0 && index < frames.len {
        let f = frames[index];
        if index != at { out.append("caused by "); }
        format(out, "[", f.code, "] "); literal(f.message[..], out);
        if f.file.len > 0 || f.line > 0 {
            out.append(" @ "); if f.file.len == 0 { out.push(63); } else { literal(f.file[..], out); }
            if f.line > 0 { format(out, ":", f.line); if f.column > 0 { format(out, ":", f.column); } }
        }
        out.push(10);
        if out.len > limit {
            while out.len > saved { out.pop(); }
            return 4;
        }
        index = f.cause;
    }
    return 0;
}
