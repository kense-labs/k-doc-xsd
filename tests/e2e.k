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
    assert(doc_xsd::validate_tree(src, x, 6, side, off) == 0 && !side); print("E2E OK");
}
