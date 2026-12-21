import std;
import error_pretty from "..";
fn main() {
    var a = [error_pretty::Frame { code: 5, message: "读\n\x1b", .. }, error_pretty::Frame { code: 6, message: "parse", file: "a.k", line: 7, column: 2, cause: 0, .. }, error_pretty::Frame { code: 7, message: "job", cause: 1, .. }];
    let expected = "[7] job\ncaused by [6] parse @ a.k:7:2\ncaused by [5] 读\\x0a\\x1b\n";
    var out = str(""); assert(error_pretty::render_lines(a[..], 2, expected.len, out) == 0 && out[..] == expected);
    assert(error_pretty::pretty_diagnostic(error_pretty::render_lines(a[..], 0, expected.len, out)) == "output limit" && out[..] == expected);
    a[2].cause = 2; assert(error_pretty::render_lines(a[..], 2, 500, out) == 2 && a[0].message[..] == "读\n\x1b");
    a[2].cause = 1; var b = str(""); assert(error_pretty::render_lines(a[..], 2, 500, b) == 0 && b[..] == out[..]);
    assert(error_pretty::chain_len(a[..], 2) == 3 && error_pretty::escaped_len("a\n\\") == 7);
    var single: u8[>..] = [];
    assert(error_pretty::render_frame(a[1], single) && single[..] == "[6] parse @ a.k:7:2");
    print("E2E OK");
}
