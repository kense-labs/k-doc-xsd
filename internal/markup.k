namespace markup;
import std;
import .text_utf8;
let NAME_LUT: u8[256] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1];
struct Node { start: i64, end_name: i64, stop: i64 = 0, parent: i64, first: i64, after: i64, next: i64 = 0, depth: i64 }
struct Attr { key: i64, end_key: i64, value: i64, stop: i64 }
struct Event { kind: i64, id: i64, start: i64, stop: i64, lo: i64 = 0, hi: i64 = 0 }
inline fn message(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 2 { return "mismatched close"; } if rc == 3 { return "duplicate attribute"; } if rc == 4 { return "invalid character or reference"; } if rc == 5 { return "depth exceeded"; } return "malformed markup"; }
inline fn space(c: u8) -> bool { return c == 32 || c == 9 || c == 10 || c == 13; }
inline fn skip(s: const u8[:], p: i64&) { var i = p; let n = s.len; while i >= 0 && i < n && space(s[i]) { i += 1; } p = i; }
inline fn initial(c: u8) -> bool { return NAME_LUT[c as i64] == 1; }
inline fn read_name(s: const u8[:], p: i64&) -> bool {
    var i = p; let n = s.len;
    if i < 0 || i >= n || NAME_LUT[s[i] as i64] != 1 { return false; }
    var colon = false; i += 1;
    while i >= 0 && i < n {
        let c = s[i];
        if c == 58 { if colon || i + 1 >= n || NAME_LUT[s[i + 1] as i64] != 1 { p = i; return false; } colon = true; }
        else if NAME_LUT[c as i64] == 0 { break; }
        i += 1;
    }
    p = i; return true;
}
inline fn name(s: const u8[:], n: Node) -> const u8[:] { return s[n.start + 1..n.end_name]; }
inline fn attr(s: const u8[:], n: Node, attrs: const Attr[:], key: const u8[:]) -> i64 {
    let alen = attrs.len; let slen = s.len;
    for j in n.first..n.after {
        if j >= 0 && j < alen { let a = attrs[j]; if a.key >= 0 && a.key <= a.end_key && a.end_key <= slen && s[a.key..a.end_key] == key { return j; } }
    }
    return -1;
}
inline fn valid(cp: i64) -> bool { return cp == 9 || cp == 10 || cp == 13 || (cp >= 32 && cp <= 55295) || (cp >= 57344 && cp <= 65533) || (cp >= 65536 && cp <= 1114111); }
fn reference(s: const u8[:], out: u8[>..]&) -> bool {
    if s == "amp" { out.push(38); } else if s == "lt" { out.push(60); } else if s == "gt" { out.push(62); } else if s == "quot" { out.push(34); } else if s == "apos" { out.push(39); }
    else {
        let n = s.len;
        if n < 2 || s[0] != 35 { return false; } let hex = s[1] == 120; let base = if hex { 16 } else { 10 }; var cp = 0;
        let first = if hex { 2 } else { 1 };
        for i in first..n { let d = ascii::hex_value(s[i]); if d < 0 || d >= base { return false; } cp = cp * base + d; if cp > 1114111 { return false; } }
        if !valid(cp) { return false; } push_utf8(out, cp);
    }
    return true;
}
fn decode(s: const u8[:], p: i64&, quote: u8, out: u8[>..]&) -> bool {
    var i = p; let n = s.len;
    while i >= 0 && i < n && s[i] != quote {
        let run = i;
        while i >= 0 && i < n { let c = s[i]; if c == quote || c == 60 || c == 38 || c == 13 || (quote == 60 && c == 93) || (quote != 60 && space(c)) { break; } i += 1; }
        if i > run && run >= 0 && i <= n { out.append(s[run..i]); }
        if i < 0 || i >= n || s[i] == quote { break; }
        let c = s[i];
        if c == 60 || (quote == 60 && i + 2 < n && c == 93 && s[i + 1] == 93 && s[i + 2] == 62) { p = i; return false; }
        if c == 38 {
            let a = i; var end = i + 1; while end >= 0 && end < n && s[end] != 59 && s[end] != quote { end += 1; }
            if end < 0 || end >= n || s[end] != 59 || !reference(s[a + 1..end], out) { p = i; return false; } i = end + 1;
        } else {
            var ch = c; i += 1; if ch == 13 { if i < n && s[i] == 10 { i += 1; } ch = 10; }
            if quote != 60 && space(ch) { ch = 32; } out.push(ch);
        }
    }
    p = i; return true;
}
fn parse(s: const u8[:], limit: i64, nodes: Node[>..]&, attrs: Attr[>..]&, events: Event[>..]&, data: u8[>..]&, p: i64&) -> i64 {
    nodes.clear(); attrs.clear(); events.clear(); data.clear(); p = 0; let slen = s.len;
    var decoder = text_utf8::Decoder { .. }; if !text_utf8::feed(decoder, s) || !text_utf8::finish(decoder) { p = text_utf8::offset(decoder); return 4; }
    for c, i in s { if (c < 32 && !space(c)) || (c == 239 && i + 2 < slen && s[i + 1] == 191 && s[i + 2] >= 190) { p = i; return 4; } }
    var parent = -1; var depth = 0; var pos: i64 = 0;
    if slen >= 3 && s[0] == 239 && s[1] == 187 && s[2] == 191 { pos = 3; }
    while pos >= 0 && pos < slen {
        if parent < 0 { skip(s, pos); if pos >= slen { break; } }
        let start = pos;
        if pos + 3 < slen && s[pos] == 60 && s[pos + 1] == 33 && s[pos + 2] == 45 && s[pos + 3] == 45 {
            pos += 4; while pos >= 0 && pos + 1 < slen && !(s[pos] == 45 && s[pos + 1] == 45) { pos += 1; }
            if pos < 0 || pos + 2 >= slen || s[pos] != 45 || s[pos + 1] != 45 || s[pos + 2] != 62 { p = pos; return 1; } pos += 3; continue;
        }
        if pos + 1 < slen && s[pos] == 60 && s[pos + 1] == 63 {
            pos += 2; if !read_name(s, pos) { p = pos; return 1; } while pos >= 0 && pos + 1 < slen && !(s[pos] == 63 && s[pos + 1] == 62) { pos += 1; }
            if pos + 1 >= slen { p = pos; return 1; } pos += 2; continue;
        }
        let is_cdata = pos + 8 < slen && s[pos] == 60 && s[pos + 1] == 33 && s[pos + 2] == 91 && s[pos..pos + 9] == "<![CDATA[";
        if s[pos] != 60 || is_cdata {
            if parent < 0 { p = pos; return 1; } let lo = data.len;
            if is_cdata {
                pos += 9; let first = pos; while pos >= 0 && pos + 2 < slen && !(s[pos] == 93 && s[pos + 1] == 93 && s[pos + 2] == 62) { pos += 1; }
                if pos < first || pos + 2 >= slen { p = pos; return 1; } data.append(s[first..pos]); pos += 3;
            } else if !decode(s, pos, 60, data) { p = pos; return 4; }
            events.push(Event { kind: 3, id: parent, start: start, stop: pos, lo: lo, hi: data.len }); continue;
        }
        if pos + 1 < slen && s[pos] == 60 && s[pos + 1] == 47 {
            if parent < 0 || parent >= nodes.len { p = pos; return 2; } pos += 2; let a = pos;
            if !read_name(s, pos) || pos < a || pos > slen || name(s, nodes[parent]) != s[a..pos] { p = start; return 2; }
            skip(s, pos); if pos < 0 || pos >= slen || s[pos] != 62 { p = pos; return 1; } pos += 1;
            events.push(Event { kind: 2, id: parent, start: start, stop: pos, .. });
            nodes[parent].stop = pos; nodes[parent].next = nodes.len; parent = nodes[parent].parent; depth -= 1; continue;
        }
        if parent < 0 && nodes.len != 0 { p = pos; return 1; } if depth >= limit { p = pos; return 5; }
        pos += 1; if !read_name(s, pos) { p = pos; return 1; } let end_name = pos; let first = attrs.len;
        loop {
            let before = pos; skip(s, pos); if pos < 0 || pos >= slen { p = pos; return 1; } if s[pos] == 47 || s[pos] == 62 { break; }
            let key = pos; if pos == before || !read_name(s, pos) || pos < key || pos > slen { p = pos; return 1; } let end_key = pos;
            let kslice = s[key..pos];
            for j in first..attrs.len { let a = attrs[j]; if a.key >= 0 && a.key <= a.end_key && a.end_key <= slen && s[a.key..a.end_key] == kslice { p = key; return 3; } }
            skip(s, pos); if pos < 0 || pos >= slen || s[pos] != 61 { p = pos; return 1; } pos += 1; skip(s, pos);
            if pos < 0 || pos >= slen || (s[pos] != 34 && s[pos] != 39) { p = pos; return 1; } let quote = s[pos]; pos += 1; let value = data.len;
            if !decode(s, pos, quote, data) { p = pos; return 4; } if pos < 0 || pos >= slen { p = pos; return 1; } pos += 1;
            attrs.push(Attr { key: key, end_key: end_key, value: value, stop: data.len });
        }
        let empty = s[pos] == 47; if empty { pos += 1; } if pos < 0 || pos >= slen || s[pos] != 62 { p = pos; return 1; } pos += 1;
        let id = nodes.len; nodes.push(Node { start: start, end_name: end_name, parent: parent, first: first, after: attrs.len, depth: depth, .. });
        events.push(Event { kind: 1, id: id, start: start, stop: pos, .. });
        if empty { if id < nodes.len { nodes[id].stop = pos; nodes[id].next = id + 1; } events.push(Event { kind: 2, id: id, start: pos, stop: pos, .. }); }
        else { parent = id; depth += 1; }
    }
    p = pos;
    if parent >= 0 { return 2; } if nodes.len == 0 { return 1; } return 0;
}
