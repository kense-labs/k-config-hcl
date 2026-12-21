import std;
import config_hcl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for depth in 1..5 {
        for max_d in 1..5 {
            for close_ok in 2 {
                var src = str("");
                for j in depth {
                    src.append("b { ");
                }
                src.append("k = 42 ");
                let closes = if close_ok == 1 { depth } else { depth - 1 };
                for j in closes {
                    src.append("} ");
                }
                let expected = close_ok == 1 && depth <= max_d;
                var doc = config_hcl::HclDoc { .. };
                let rc = config_hcl::parse_blocks(doc, src[..], max_d);
                let actual = rc == 0;
                let post = if expected {
                    doc.block_count == depth && doc.attr_count == 1 && doc.max_seen_depth == depth && config_hcl::has_attr(doc, "b", "k") && config_hcl::lookup_attr_or(doc, "b", "missing", "d") == "d" && config_hcl::count_block_attrs(doc, "b") == 1
                } else {
                    doc.block_count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
