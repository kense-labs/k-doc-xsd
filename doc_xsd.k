namespace doc_xsd;
import std;
import .internal.markup;
import .internal.ns;
struct Rule { lo: i64, hi: i64, min: i64, max: i64, kind: i64 }
inline fn xsd_diagnostic(rc: i64) -> const u8[:] { if rc == 9 { return "unsupported or invalid schema"; } if rc == 10 { return "unexpected element"; } if rc == 11 { return "missing required element"; } if rc == 12 { return "invalid simple value"; } if rc == 13 { return "unexpected attribute or text"; } return markup::message(rc); }
inline fn schema_uri() -> const u8[:] { return "http://www.w3.org/2001/XMLSchema"; }
inline fn count(s: const u8[:], upper: bool) -> i64 {
    if upper && s == "unbounded" { return 9223372036854775807; }
    if s.len == 0 { return -1; } for c in s { if !ascii::is_digit(c) { return -1; } }
    let v, ok = parse_int(s); return if ok { v } else { -1 };
}
fn schema(s: const u8[:], limit: i64, rules: Rule[>..]&, data: u8[>..]&, off: i64&) -> i64 {
    var nodes: markup::Node[>..] = []; var attrs: markup::Attr[>..] = []; var events: markup::Event[>..] = [];
    let rc = markup::parse(s, limit, nodes, attrs, events, data, off); if rc != 0 { return rc; }
    let err = ns::validate(s, nodes, attrs, data, off); if err != 0 { return 9; }
    for e in events { if e.kind == 3 && trim(data[e.lo..e.hi]).len != 0 { off = e.start; return 9; } }
    if nodes.len < 4 { return 9; }
    for n, i in nodes {
        off = n.start; let q = markup::name(s, n);
        if ns::uri(s, nodes, attrs, data, i, q, false) != schema_uri() { return 9; }
        let tag = if i == 0 { "schema" } else if i == 2 { "complexType" } else if i == 3 { "sequence" } else { "element" };
        if ns::local(q) != tag || n.depth != (if i < 4 { i } else { 4 }) { return 9; }
        var r = Rule { lo: 0, hi: 0, min: 1, max: 1, kind: 0 };
        for j in n.first..n.after {
            let a = attrs[j]; let key = s[a.key..a.end_key]; if ns::declaration(key) { continue; } off = a.key; let val = data[a.value..a.stop];
            if tag == "element" && key == "name" {
                var p = 0; if !markup::read_name(val, p) || p != val.len || ns::local(val) != val { return 9; }
                r.lo = a.value; r.hi = a.stop;
            } else if i >= 4 && key == "minOccurs" { r.min = count(val, false); }
            else if i >= 4 && key == "maxOccurs" { r.max = count(val, true); }
            else if i >= 4 && key == "type" {
                if ns::uri(s, nodes, attrs, data, i, val, false) != schema_uri() { return 9; }
                let t = ns::local(val); r.kind = if t == "string" { 1 } else if t == "integer" { 2 } else if t == "boolean" { 3 } else if t == "decimal" { 4 } else { 0 };
            } else { return 9; }
        }
        if tag == "element" {
            if r.lo == r.hi || r.min < 0 || r.max < r.min || (i >= 4 && r.kind == 0) { return 9; }
            for j in 1..rules.len { let prev = rules[j]; if data[prev.lo..prev.hi] == data[r.lo..r.hi] { return 9; } }
            rules.push(r);
        }
    }
    return 0;
}
inline fn valid(value: const u8[:], kind: i64) -> bool {
    if kind == 1 { return true; } let s = trim(value);
    if kind == 3 { return s == "true" || s == "false" || s == "0" || s == "1"; }
    var dot = false; var digit = false;
    for c, i in s {
        if i == 0 && (c == 45 || c == 43) { continue; }
        if kind == 4 && c == 46 && !dot { dot = true; continue; }
        if !ascii::is_digit(c) { return false; } digit = true;
    }
    return digit;
}
inline fn is_valid_simple_value(value: const u8[:], type_name: const u8[:]) -> bool {
    let kind = if type_name == "string" { 1 } else if type_name == "integer" { 2 } else if type_name == "boolean" { 3 } else if type_name == "decimal" { 4 } else { 0 };
    if kind == 0 { return false; }
    return valid(value, kind);
}
fn validate_schema(xsd: const u8[:], limit: i64, off: i64&) -> i64 {
    var rules: Rule[>..] = []; var names = str("");
    let rc = schema(xsd, limit, rules, names, off);
    if rc == 0 { off = xsd.len; }
    return rc;
}
fn schema_root_name(xsd: const u8[:], limit: i64, out: u8[>..]&, off: i64&) -> i64 {
    out.clear();
    var rules: Rule[>..] = []; var names = str("");
    let rc = schema(xsd, limit, rules, names, off);
    if rc != 0 { return rc; }
    let root = rules[0];
    out.append(names[root.lo..root.hi]);
    off = xsd.len;
    return 0;
}
fn schema_element_count(xsd: const u8[:], limit: i64, count_out: i64&, off: i64&) -> i64 {
    count_out = 0;
    var rules: Rule[>..] = []; var names = str("");
    let rc = schema(xsd, limit, rules, names, off);
    if rc != 0 { return rc; }
    count_out = rules.len - 1;
    off = xsd.len;
    return 0;
}
inline fn is_valid(src: const u8[:], xsd: const u8[:], limit: i64) -> bool {
    var side = false; var off = 0;
    return validate_tree(src, xsd, limit, side, off) == 0;
}
fn validate_tree(src: const u8[:], xsd: const u8[:], limit: i64, in_schema: bool&, off: i64&) -> i64 {
    in_schema = true; var rules: Rule[>..] = []; var names = str(""); let status = schema(xsd, limit, rules, names, off); if status != 0 { return status; }
    in_schema = false; var nodes: markup::Node[>..] = []; var attrs: markup::Attr[>..] = []; var events: markup::Event[>..] = []; var data = str("");
    let rc = markup::parse(src, limit, nodes, attrs, events, data, off); if rc != 0 { return rc; }
    let root = rules[0]; if markup::name(src, nodes[0]) != names[root.lo..root.hi] { off = nodes[0].start; return 10; }
    var cursor = 1; var seen = 0; var text = str("");
    for e in events {
        let n = nodes[e.id]; off = e.start;
        if e.kind == 1 {
            if n.after > n.first { off = attrs[n.first].key; return 13; }
            if n.depth == 0 { continue; } if n.depth != 1 { return 10; }
            let name = markup::name(src, n);
            while cursor < rules.len {
                let r = rules[cursor]; if name == names[r.lo..r.hi] && seen < r.max { break; }
                if seen < r.min { return 11; } cursor += 1; seen = 0;
            }
            if cursor == rules.len { return 10; } seen += 1; text.clear();
        } else if e.kind == 3 {
            if e.id == 0 { if trim(data[e.lo..e.hi]).len > 0 { return 13; } } else { text.append(data[e.lo..e.hi]); }
        } else if e.id != 0 && !valid(text, rules[cursor].kind) { off = n.start; return 12; }
    }
    while cursor < rules.len { if seen < rules[cursor].min { return 11; } cursor += 1; seen = 0; }
    off = src.len; return 0;
}
