namespace codec_thrift;

import std;

struct Field { id: i64, kind: i64, number: i64, start: i64, payload: i64, stop: i64 }

inline fn thrift_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "short read"; }
    if rc == 2 { return "invalid type"; }
    if rc == 3 { return "integer overflow"; }
    if rc == 4 { return "depth exceeded"; }
    if rc == 5 { return "trailing bytes"; }
    return "invalid boolean";
}

inline fn unsigned_value(s: const u8[:], p: i64&, width: i64, v: u64&) -> i64 {
    let slen = s.len;
    if p < 0 || p >= slen { v = 0; return 1; }
    let c0 = s[p];
    if c0 < 128 {
        if width <= 7 && (c0 as i64) >= (1 << width) { v = 0; return 3; }
        v = c0;
        p += 1;
        return 0;
    }
    v = c0 & 127;
    p += 1;
    var shift = 7;
    while shift < width {
        if p >= slen { return 1; }
        let c = s[p];
        if width - shift <= 7 && (c as i64) >= (1 << (width - shift)) { break; }
        v |= ((c & 127) as u64) << shift;
        p += 1;
        if c < 128 { return 0; }
        shift += 7;
    }
    return 3;
}

inline fn integer(s: const u8[:], p: i64&, width: i64, value: i64&) -> i64 {
    var bits: u64 = 0;
    let rc = unsigned_value(s, p, width, bits);
    if rc != 0 { return rc; }
    value = ((bits >> 1) as i64) ^ -((bits & 1) as i64);
    return 0;
}

inline fn size(s: const u8[:], p: i64&, v: i64&) -> i64 {
    var n: u64 = 0;
    let rc = unsigned_value(s, p, 31, n);
    if rc == 0 { v = n as i64; }
    return rc;
}

inline fn allowed(t: i64) -> bool { return t > 0 && t <= 13; }

inline fn write_varint(v: u64, out: u8[>..]&) -> bool {
    var u = v;
    while u >= 128 {
        out.push(((u & 127) | 128) as! u8);
        u >>= 7;
    }
    out.push(u as! u8);
    return true;
}

inline fn write_zigzag(v: i64, out: u8[>..]&) -> bool {
    return write_varint(((v << 1) ^ (v >> 63)) as u64, out);
}

inline fn write_field_header(field_id: i64, last_id: i64&, kind: i64, out: u8[>..]&) -> bool {
    if field_id < -32768 || field_id > 32767 || !allowed(kind) { return false; }
    let delta = field_id - last_id;
    if delta > 0 && delta <= 15 {
        out.push(((delta << 4) | kind) as! u8);
    } else {
        out.push(kind as! u8);
        write_zigzag(field_id, out);
    }
    last_id = field_id;
    return true;
}

inline fn write_bool_field(field_id: i64, last_id: i64&, value: bool, out: u8[>..]&) -> bool {
    return write_field_header(field_id, last_id, if value { 1 } else { 2 }, out);
}

inline fn write_i32_field(field_id: i64, last_id: i64&, value: i64, out: u8[>..]&) -> bool {
    if value < -2147483648 || value > 2147483647 { return false; }
    if !write_field_header(field_id, last_id, 5, out) { return false; }
    return write_zigzag(value, out);
}

inline fn write_binary_field(field_id: i64, last_id: i64&, data: const u8[:], out: u8[>..]&) -> bool {
    if !write_field_header(field_id, last_id, 8, out) { return false; }
    write_varint(data.len as u64, out);
    out.append(data);
    return true;
}

inline fn write_struct_stop(out: u8[>..]&) -> bool {
    out.push(0);
    return true;
}

recursive fn consume(s: const u8[:], p: i64&, t: i64, depth: i64, root: bool, embedded: bool, fields: Field[>..]&, number: i64&, payload: i64&) -> i64 {
    if !allowed(t) { return 2; }
    if t <= 2 {
        if embedded { number = if t == 1 { 1 } else { 0 }; return 0; }
        if p < 0 || p >= s.len { return 1; }
        if s[p] != 1 && s[p] != 2 { return 6; }
        p += 1;
        return 0;
    }
    if t == 3 {
        if p < 0 || p >= s.len { return 1; }
        number = s[p];
        if number >= 128 { number -= 256; }
        p += 1;
        return 0;
    }
    if t >= 4 && t <= 6 {
        return integer(s, p, if t == 4 { 16 } else if t == 5 { 32 } else { 64 }, number);
    }
    if t == 7 || t == 8 || t == 13 {
        var n = if t == 13 { 16 } else { 8 };
        if t == 8 {
            let rc = size(s, p, n);
            if rc != 0 { return rc; }
            payload = p;
        }
        if n > s.len - p { return 1; }
        p += n;
        return 0;
    }
    if depth <= 0 { return 4; }
    if t == 12 {
        var last = 0;
        loop {
            if p < 0 || p >= s.len { return 1; }
            let start = p;
            let tag = s[p] as i64;
            p += 1;
            if tag == 0 { break; }
            let kind = tag & 15;
            let delta = tag >> 4;
            if delta == 0 {
                let err = integer(s, p, 16, last);
                if err != 0 { return err; }
            } else {
                last += delta;
                if last > 32767 { return 3; }
            }
            let body = p;
            number = 0;
            payload = p;
            let rc = consume(s, p, kind, depth - 1, false, true, fields, number, payload);
            if rc != 0 { return rc; }
            if kind >= 9 && kind <= 12 { number = 0; payload = body; }
            if root { fields.push(Field { id: last, kind: kind, number: number, start: start, payload: payload, stop: p }); }
        }
        return 0;
    }
    var count = 0;
    var first = 0;
    var second = 0;
    if t == 11 {
        let rc = size(s, p, count);
        if rc != 0 { return rc; }
        if count == 0 { return 0; }
        if p < 0 || p >= s.len { return 1; }
        first = s[p] >> 4;
        second = s[p] & 15;
        p += 1;
        if !allowed(second) { return 2; }
    } else {
        if p < 0 || p >= s.len { return 1; }
        count = s[p] >> 4;
        first = s[p] & 15;
        p += 1;
        if count == 15 {
            let rc = size(s, p, count);
            if rc != 0 { return rc; }
        }
    }
    if !allowed(first) { return 2; }
    for i in count {
        number = 0;
        payload = p;
        let rc = consume(s, p, first, depth - 1, false, false, fields, number, payload);
        if rc != 0 { return rc; }
        if t == 11 {
            let err = consume(s, p, second, depth - 1, false, false, fields, number, payload);
            if err != 0 { return err; }
        }
    }
    return 0;
}

fn decode_struct(src: const u8[:], limit: i64, out: Field[>..]&, offset: i64&) -> i64 {
    offset = 0;
    if limit > 128 { return 4; }
    let base = out.len;
    var val = 0;
    var at = 0;
    let rc = consume(src, offset, 12, limit, true, false, out, val, at);
    if rc != 0 {
        while out.len > base { out.pop(); }
        return rc;
    }
    if offset != src.len {
        while out.len > base { out.pop(); }
        return 5;
    }
    return 0;
}
