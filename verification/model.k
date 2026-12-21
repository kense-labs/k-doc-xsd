import std;
import doc_xsd from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for lo in 3 { for hi in 4 { for count in 5 { for value in ["-02", "1.2", "1"] {
        var x = str("<schema xmlns='http://www.w3.org/2001/XMLSchema'><element name='r'><complexType><sequence><element name='v' type='integer' minOccurs='"); format(x, lo); x.append("' maxOccurs='"); format(x, hi); x.append("'/></sequence></complexType></element></schema>");
        var src = str("<r>"); for i in count { src.append("<v>"); src.append(value); src.append("</v>"); } src.append("</r>");
        var side = false; var off = 0; let rc = doc_xsd::validate_tree(src, x, 5, side, off);
        let valid = lo <= count && count <= hi && (value != "1.2" || count == 0);
        let ok = if lo > hi { side && rc == 9 } else if count > 0 && hi > 0 && value == "1.2" { !side && rc == 12 && off == 3 } else if count > hi { !side && rc == 10 } else if count < lo { !side && rc == 11 } else { !side && off == src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
    let sx = "<schema xmlns='http://www.w3.org/2001/XMLSchema'><element name='r'><complexType><sequence><element name='v' type='integer' minOccurs='1' maxOccurs='2'/></sequence></complexType></element></schema>";
    var soff = 0; var rname = str(""); var ecount = 0;
    let s_ok = doc_xsd::validate_schema(sx, 5, soff) == 0 && doc_xsd::schema_root_name(sx, 5, rname, soff) == 0 && rname == "r" && doc_xsd::schema_element_count(sx, 5, ecount, soff) == 0 && ecount == 1;
    law(k, true, s_ok, s_ok && doc_xsd::is_valid("<r><v>7</v></r>", sx, 5) && !doc_xsd::is_valid("<r/>", sx, 5)); k += 1;
    let v_ok = doc_xsd::is_valid_simple_value("-42", "integer") && !doc_xsd::is_valid_simple_value("1.5", "integer") && doc_xsd::is_valid_simple_value("1.5", "decimal") && doc_xsd::is_valid_simple_value("true", "boolean");
    law(k, true, v_ok, v_ok);
}
