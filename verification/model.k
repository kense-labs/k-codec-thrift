import std;
import codec_thrift from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    var src: u8[>..] = [];
    var out: codec_thrift::Field[>..] = [];
    for delta in 1..16 { for count in 4 { for n in 4 {
        src.clear(); out.clear();
        src.push((delta * 16 + 9) as u8); src.push((count * 16 + 3) as u8); for j in n { src.push(255); } src.push(0);
        var p = 0; let rc = codec_thrift::decode_struct(src, 2, out, p);
        let valid = count == n;
        let ok = if valid { out.len == 1 && out[0].id == delta && out[0].kind == 9 && out[0].stop == 2 + n && p == src.len } else { out.len == 0 && p <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } }
    for j in 16 {
        src.clear(); out.clear();
        var last = 0;
        let xv = j * 19 - 150;
        let ok1 = codec_thrift::write_i32_field(1, last, xv, src)
            && codec_thrift::write_bool_field(2, last, (j & 1) == 1, src)
            && codec_thrift::write_struct_stop(src);
        var p = 0;
        let rc = codec_thrift::decode_struct(src, 2, out, p);
        let post = ok1 && rc == 0 && out.len == 2 && out[0].number == xv && out[1].number == (j & 1);
        law(k, true, rc == 0, post); k += 1;
    }
}
