import std;
import error_pretty from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let texts = ["x", "\\", "\r", "\x7f", "中"]; let escaped = ["x", "\\\\", "\\x0d", "\\x7f", "中"]; let suffix = ["", " @ ?:2", " @ f:2:3"];
    var k = 0;
    var expected: u8[>..] = [];
    var out: u8[>..] = [];
    for i in 5 { for loc in 3 { for nested in 2 { for offset in 5 {
        let a = [error_pretty::Frame { code: 2, message: texts[i], file: if loc == 2 { "f" } else { "" }, line: if loc > 0 { 2 } else { 0 }, column: if loc == 2 { 3 } else { 0 }, .. }, error_pretty::Frame { code: 3, message: "op", cause: 0, .. }];
        expected.clear();
        format(expected, "!", if nested == 1 { "[3] op\ncaused by " } else { "" }, "[2] ", escaped[i], suffix[loc], "\n");
        out.clear(); out.push('!');
        let rc = error_pretty::render_lines(a[..], nested, expected.len + offset - 2, out);
        let want = offset >= 2; let ok = if want { out[..] == expected[..] } else { out[..] == "!" && rc == 4 };
        law(k, want, rc == 0, ok && a[0].message[..] == texts[i] && error_pretty::escaped_len(texts[i]) == escaped[i].len && error_pretty::chain_len(a[..], nested) == nested + 1); k += 1;
    } } } }
}
