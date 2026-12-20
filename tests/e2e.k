import std;
import config_hcl from "..";

fn main() {
    var doc = config_hcl::HclDoc { .. };
    let hcl = "service \"api\" {\n  port = 8080\n  tls = \"on\"\n}\n";
    let rc = config_hcl::parse_blocks(doc, hcl, 4);
    assert(rc == 0 && doc.block_count == 1 && doc.attr_count == 2);
    assert(config_hcl::lookup_attr(doc, "service", "port") == "8080");
    assert(config_hcl::lookup_attr(doc, "service", "tls") == "on");

    // Depth exceeded rejected
    let deep = "a { b { c { x = 1 } } }";
    let rc_d = config_hcl::parse_blocks(doc, deep, 2);
    assert(rc_d == 4 && config_hcl::hcl_diagnostic(rc_d) == "depth_exceeded");
    assert(doc.block_count == 1);

    // Unbalanced brace rejected
    var d2 = config_hcl::HclDoc { .. };
    let rc_u = config_hcl::parse_blocks(d2, "svc { x = 1", 4);
    assert(rc_u == 3 && config_hcl::hcl_diagnostic(rc_u) == "unbalanced_braces");
    print("E2E OK");
}
