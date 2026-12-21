namespace ns;
import std;
import .markup;
inline fn xml_uri() -> const u8[:] { return "http://www.w3.org/XML/1998/namespace"; }
inline fn xmlns_uri() -> const u8[:] { return "http://www.w3.org/2000/xmlns/"; }
inline fn local(q: const u8[:]) -> const u8[:] { let a, b, ok = split_once(q, ":"); if ok { return b; } return q; }
inline fn declaration(q: const u8[:]) -> bool { return q == "xmlns" || starts_with(q, "xmlns:"); }
fn lookup(src: const u8[:], nodes: const markup::Node[:], attrs: const markup::Attr[:], id: i64, prefix: const u8[:]) -> i64 {
    var i = id; let nlen = nodes.len; let alen = attrs.len; let slen = src.len;
    while i >= 0 && i < nlen {
        let n = nodes[i];
        for j in n.first..n.after {
            if j >= 0 && j < alen {
                let a = attrs[j];
                if a.key >= 0 && a.key <= a.end_key && a.end_key <= slen {
                    let key = src[a.key..a.end_key];
                    if (prefix.len == 0 && key == "xmlns") || (starts_with(key, "xmlns:") && key[6..] == prefix) { return j; }
                }
            }
        }
        i = n.parent;
    }
    return if prefix.len == 0 { -1 } else { -2 };
}
inline fn uri(src: const u8[:], nodes: const markup::Node[:], attrs: const markup::Attr[:], data: const u8[:], id: i64, q: const u8[:], attribute: bool) -> const u8[:] {
    let prefix, b, ok = split_once(q, ":");
    if !ok && attribute { return ""; } if ok && prefix == "xml" { return xml_uri(); }
    let j = lookup(src, nodes, attrs, id, if ok { prefix } else { "" });
    if j < 0 || j >= attrs.len { return ""; }
    let a = attrs[j]; return if a.value >= 0 && a.value <= a.stop && a.stop <= data.len { data[a.value..a.stop] } else { "" };
}
fn validate(src: const u8[:], nodes: const markup::Node[:], attrs: const markup::Attr[:], data: const u8[:], offset: i64&) -> i64 {
    let alen = attrs.len; let slen = src.len; let dlen = data.len;
    for n, id in nodes {
        for j in n.first..n.after {
            if j < 0 || j >= alen { continue; }
            let a = attrs[j]; if a.key < 0 || a.end_key > slen || a.key > a.end_key { continue; }
            let key = src[a.key..a.end_key]; if !declaration(key) { continue; }
            let value = if a.value >= 0 && a.value <= a.stop && a.stop <= dlen { data[a.value..a.stop] } else { "" };
            offset = a.key;
            if key == "xmlns:xmlns" || (key != "xmlns" && value.len == 0) || value == xmlns_uri() || (key == "xmlns:xml") != (value == xml_uri()) { return 7; }
        }
        let name = markup::name(src, n); let prefix, suffix, ok = split_once(name, ":");
        if ok && prefix != "xml" && lookup(src, nodes, attrs, id, prefix) < 0 { offset = n.start + 1; return 6; }
        for j in n.first..n.after {
            if j < 0 || j >= alen { continue; }
            let a = attrs[j]; if a.key < 0 || a.end_key > slen || a.key > a.end_key { continue; }
            let key = src[a.key..a.end_key]; if declaration(key) { continue; }
            offset = a.key; let p, l, has = split_once(key, ":"); if has && p != "xml" && lookup(src, nodes, attrs, id, p) < 0 { return 6; }
            let u = uri(src, nodes, attrs, data, id, key, true);
            for k in n.first..j {
                if k < 0 || k >= alen { continue; }
                let old = attrs[k]; if old.key < 0 || old.end_key > slen || old.key > old.end_key { continue; }
                let q = src[old.key..old.end_key];
                if !declaration(q) && local(q) == local(key) && uri(src, nodes, attrs, data, id, q, true) == u { return 3; }
            }
        }
    }
    offset = slen; return 0;
}
