import std;
import codec_thrift from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for delta in 1..16 { for count in 4 { for n in 4 {
        var src = str(""); src.push((delta * 16 + 9) as u8); src.push((count * 16 + 3) as u8); for j in n { src.push(255); } src.push(0);
        var p = 0; var out: codec_thrift::Field[>..] = []; let rc = codec_thrift::decode_struct(src, 2, out, p);
        let valid = count == n;
        let ok = if valid { out.len == 1 && out[0].id == delta && out[0].kind == 9 && out[0].stop == 2 + n && p == src.len } else { out.len == 0 && p <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
}
