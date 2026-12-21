import std;
import codec_thrift from "..";
fn main() {
    // Apache Thrift Python 0.25.0 TCompactProtocol, I32(-300), BOOL, STRING, LIST<I64>.
    let s = "\x15\xd7\x04\x11\x08\x2c\x03茶\x19\x26\x02\x03\x00";
    var out: codec_thrift::Field[>..] = []; var p = 0;
    assert(codec_thrift::decode_struct("\x00", 1, out, p) == 0 && out.len == 0);
    assert(codec_thrift::decode_struct(s, 2, out, p) == 0 && out.len == 4 && out[0].number == -300 && out[1].number == 1 && out[2].id == 22 && s[out[2].payload..out[2].stop] == "茶" && out[3].id == 23);
    for i in s.len { assert(codec_thrift::decode_struct(s[0..i], 2, out, p) == 1 && p <= i && out.len == 4); }
    assert(codec_thrift::thrift_diagnostic(codec_thrift::decode_struct(s, 1, out, p)) == "depth exceeded");
    assert(codec_thrift::decode_struct("\x14\xff\xff\x04\x00", 1, out, p) == 3);
    assert(codec_thrift::decode_struct("\x19\x11\x03\x00", 2, out, p) == 6);
    var other: codec_thrift::Field[>..] = []; assert(codec_thrift::decode_struct("\x1b\x01\x8c\x01k\x12\x00\x00", 3, other, p) == 0 && other.len == 1);
    assert(codec_thrift::decode_struct(s, 2, other, p) == 0 && other[3].payload == out[2].payload);
    var enc: u8[>..] = []; var last = 0;
    assert(codec_thrift::write_i32_field(1, last, -300, enc));
    assert(codec_thrift::write_bool_field(2, last, true, enc));
    assert(codec_thrift::write_binary_field(22, last, "茶", enc));
    assert(codec_thrift::write_struct_stop(enc));
    var dec: codec_thrift::Field[>..] = [];
    assert(codec_thrift::decode_struct(enc, 2, dec, p) == 0 && dec.len == 3);
    assert(dec[0].id == 1 && dec[0].number == -300 && dec[1].id == 2 && dec[1].number == 1 && dec[2].id == 22 && enc[dec[2].payload..dec[2].stop] == "茶");
    print("E2E OK");
}
