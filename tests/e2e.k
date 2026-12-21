import std;
import config_hcl from "..";

fn main() {
    var doc = config_hcl::HclDoc { .. };
    let hcl = "service \"api\" {\n  port = 8080\n  tls = \"on\"\n}\n";
    let rc = config_hcl::parse_blocks(doc, hcl, 4);
    assert(rc == 0 && doc.block_count == 1 && doc.attr_count == 2);
    assert(config_hcl::lookup_attr(doc, "service", "port") == "8080");
    assert(config_hcl::lookup_attr(doc, "service", "tls") == "on");
    assert(config_hcl::has_attr(doc, "service", "port") && !config_hcl::has_attr(doc, "service", "missing"));
    assert(config_hcl::lookup_attr_or(doc, "service", "missing", "fallback") == "fallback");
    assert(config_hcl::lookup_attr_or(doc, "service", "tls", "off") == "on");
    assert(config_hcl::count_block_attrs(doc, "service") == 2 && config_hcl::count_block_attrs(doc, "other") == 0);

    // Depth exceeded rejected
    let deep = "a { b { c { x = 1 } } }";
    let rc_d = config_hcl::parse_blocks(doc, deep, 2);
    assert(rc_d == 4 && config_hcl::hcl_diagnostic(rc_d) == "depth_exceeded");
    assert(doc.block_count == 1);

    // Unbalanced brace rejected
    var d2 = config_hcl::HclDoc { .. };
    let rc_u = config_hcl::parse_blocks(d2, "svc { x = 1", 4);
    assert(rc_u == 3 && config_hcl::hcl_diagnostic(rc_u) == "unbalanced_braces");

    // Comments, escaped quotes, missing attr, and all error/diagnostic paths
    assert(config_hcl::lookup_attr(doc, "service", "missing") == "");
    var d3 = config_hcl::HclDoc { .. };
    assert(config_hcl::parse_blocks(d3, "# header\nsvc \"lbl\" {\n  msg = \"a\\\"b\"\n}\n", 4) == 0);
    assert(config_hcl::parse_blocks(d3, "}", 4) == 3);
    assert(config_hcl::parse_blocks(d3, "!", 4) == 1);
    assert(config_hcl::parse_blocks(d3, "a =", 4) == 1);
    assert(config_hcl::parse_blocks(d3, "a = \"unterm", 4) == 2);
    assert(config_hcl::parse_blocks(d3, "a = !", 4) == 1);
    assert(config_hcl::parse_blocks(d3, "a = 01234567890123456789012345678901234567890123456789012345678901234", 4) == 5);
    assert(config_hcl::parse_blocks(d3, "svc \"unterm", 4) == 2);
    assert(config_hcl::parse_blocks(d3, "svc", 4) == 1);
    assert(config_hcl::hcl_diagnostic(0) == "ok");
    assert(config_hcl::hcl_diagnostic(1) == "unexpected_token");
    assert(config_hcl::hcl_diagnostic(2) == "unterminated_string");
    assert(config_hcl::hcl_diagnostic(5) == "capacity_exceeded");
    print("E2E OK");
}
