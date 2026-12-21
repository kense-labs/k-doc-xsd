import std;
import doc_xsd from "..";
fn main() {
    let x = "<xs:schema xmlns:xs='http://www.w3.org/2001/XMLSchema'><xs:element name='feed'><xs:complexType><xs:sequence><xs:element name='title' type='xs:string'/><xs:element name='active' type='xs:boolean' minOccurs='0'/><xs:element name='price' type='xs:decimal'/></xs:sequence></xs:complexType></xs:element></xs:schema>";
    let src = "<feed><title>茶&amp;水</title><active>tr<!--c-->ue</active><price>-.5</price></feed>";
    var side = false; var off = 0; assert(doc_xsd::validate_tree(src, x, 6, side, off) == 0 && !side && off == src.len);
    assert(doc_xsd::xsd_diagnostic(doc_xsd::validate_tree("<feed><price>1</price></feed>", x, 6, side, off)) == "missing required element" && off == 6);
    assert(doc_xsd::validate_tree("<feed><title/><price>1e2</price></feed>", x, 6, side, off) == 12 && off == 14);
    assert(doc_xsd::validate_tree("<feed></x>", x, 6, side, off) == 2 && off == 6);
    assert(doc_xsd::validate_tree("", x, 6, side, off) == 1 && !side);
    assert(doc_xsd::validate_tree(src, "<x a='1' a='2'/>", 6, side, off) == 3 && side && off == 9);
    assert(doc_xsd::validate_tree("<?xml version='1.0'?><feed><title>&#x41;&#65;<![CDATA[😀]]></title><price>1</price></feed>", x, 6, side, off) == 0);
    assert(doc_xsd::validate_tree("<feed><title>&bad;</title></feed>", x, 6, side, off) == 4);
    assert(doc_xsd::validate_tree("<p:feed/>", x, 6, side, off) != 0);
    assert(doc_xsd::validate_tree("<feed/>", "<p:schema/>", 6, side, off) != 0);
    assert(doc_xsd::validate_tree("<feed>\xff</feed>", x, 6, side, off) != 0);
    for rc in 14 { assert(doc_xsd::xsd_diagnostic(rc).len > 0); }
    assert(doc_xsd::validate_schema(x, 6, off) == 0 && off == x.len);
    assert(doc_xsd::validate_schema("<p:schema/>", 6, off) == 9);
    var root_name = str("");
    assert(doc_xsd::schema_root_name(x, 6, root_name, off) == 0 && root_name == "feed");
    var elem_count = 0;
    assert(doc_xsd::schema_element_count(x, 6, elem_count, off) == 0 && elem_count == 3);
    assert(doc_xsd::is_valid(src, x, 6));
    assert(!doc_xsd::is_valid("<feed><price>1</price></feed>", x, 6));
    assert(doc_xsd::is_valid_simple_value("42", "integer"));
    assert(!doc_xsd::is_valid_simple_value("4.2", "integer"));
    assert(doc_xsd::is_valid_simple_value("-.5", "decimal"));
    assert(doc_xsd::is_valid_simple_value("true", "boolean"));
    assert(!doc_xsd::is_valid_simple_value("yes", "boolean"));
    assert(doc_xsd::is_valid_simple_value("hello", "string"));
    assert(!doc_xsd::is_valid_simple_value("hello", "unknown"));
    assert(doc_xsd::validate_tree(src, x, 6, side, off) == 0 && !side); print("E2E OK");
}
