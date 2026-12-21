namespace config_hcl;

import std;
import .internal.config_hcl_core;

struct HclAttr {
    blk:   u8[..47] = "",
    key:   u8[..47] = "",
    value: u8[..63] = "",
}

struct HclDoc {
    attrs:          HclAttr[32] = [HclAttr { .. }; 32],
    attr_count:     i64         = 0,
    block_count:    i64         = 0,
    max_seen_depth: i64         = 0,
    error_pos:      i64         = 0,
}

inline fn hcl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "unexpected_token";
    }
    if rc == 2 {
        return "unterminated_string";
    }
    if rc == 3 {
        return "unbalanced_braces";
    }
    if rc == 4 {
        return "depth_exceeded";
    }
    return "capacity_exceeded";
}

inline fn lookup_attr(doc: HclDoc&, blk: const u8[:], key: const u8[:]) -> const u8[:] {
    for i in doc.attr_count {
        if doc.attrs[(i) & 31].blk[..] == blk && doc.attrs[(i) & 31].key[..] == key {
            return doc.attrs[(i) & 31].value[..];
        }
    }
    return "";
}

inline fn has_attr(doc: HclDoc&, blk: const u8[:], key: const u8[:]) -> bool {
    for i in doc.attr_count {
        if doc.attrs[(i) & 31].blk[..] == blk && doc.attrs[(i) & 31].key[..] == key {
            return true;
        }
    }
    return false;
}

inline fn lookup_attr_or(doc: HclDoc&, blk: const u8[:], key: const u8[:], fallback: const u8[:]) -> const u8[:] {
    for i in doc.attr_count {
        if doc.attrs[(i) & 31].blk[..] == blk && doc.attrs[(i) & 31].key[..] == key {
            return doc.attrs[(i) & 31].value[..];
        }
    }
    return fallback;
}

inline fn count_block_attrs(doc: HclDoc&, blk: const u8[:]) -> i64 {
    var n: i64 = 0;
    for i in doc.attr_count {
        if doc.attrs[(i) & 31].blk[..] == blk {
            n += 1;
        }
    }
    return n;
}

fn parse_blocks(doc: HclDoc&, src: const u8[:], max_depth: i64) -> i64 {
    var next = HclDoc { .. };
    var pos:       i64      = 0;
    var depth:     i64      = 0;
    var cur_block: u8[..47] = "";

    while pos < src.len {
        config_hcl_core::skip_ws(src, pos);
        if pos >= src.len {
            break;
        }
        if config_hcl_core::_k_at(src[..], pos) == 125 {
            if depth == 0 {
                doc.error_pos = pos;
                return 3;
            }
            depth -= 1;
            if depth == 0 {
                cur_block = "";
            }
            pos += 1;
            continue;
        }
        let s, e = config_hcl_core::read_ident(src, pos);
        if e == s || e - s > 47 {
            doc.error_pos = pos;
            return 1;
        }
        let name = config_hcl_core::_k_sub(src[..], s, e);
        config_hcl_core::skip_ws(src, pos);
        if pos < src.len && config_hcl_core::_k_at(src[..], pos) == 61 {
            pos += 1;
            config_hcl_core::skip_ws(src, pos);
            if pos >= src.len {
                doc.error_pos = pos;
                return 1;
            }
            var vs: i64 = 0;
            var ve: i64 = 0;
            if config_hcl_core::_k_at(src[..], pos) == 34 {
                let qs, qe, ok = config_hcl_core::read_quoted(src, pos);
                if !ok {
                    doc.error_pos = pos;
                    return 2;
                }
                vs = qs;
                ve = qe;
            } else {
                let is_, ie_ = config_hcl_core::read_ident(src, pos);
                if ie_ == is_ {
                    doc.error_pos = pos;
                    return 1;
                }
                vs = is_;
                ve = ie_;
            }
            if ve - vs > 63 || next.attr_count >= 32 {
                doc.error_pos = pos;
                return 5;
            }
            next.attrs[(next.attr_count) & 31] = HclAttr { blk: cur_block[..], key: name, value: config_hcl_core::_k_sub(src[..], vs, ve) };
            next.attr_count += 1;
        } else {
            // Optional string label before '{'
            if pos < src.len && config_hcl_core::_k_at(src[..], pos) == 34 {
                let ls, le, ok = config_hcl_core::read_quoted(src, pos);
                if !ok {
                    doc.error_pos = pos;
                    return 2;
                }
                let _ = le - ls;
                config_hcl_core::skip_ws(src, pos);
            }
            if pos >= src.len || config_hcl_core::_k_at(src[..], pos) != 123 {
                doc.error_pos = pos;
                return 1;
            }
            pos += 1;
            depth += 1;
            if depth > next.max_seen_depth {
                next.max_seen_depth = depth;
            }
            if depth > max_depth {
                doc.error_pos = pos;
                return 4;
            }
            cur_block = name;
            next.block_count += 1;
        }
    }
    if depth != 0 {
        doc.error_pos = pos;
        return 3;
    }
    for i in next.attr_count {
        doc.attrs[(i) & 31] = next.attrs[(i) & 31];
    }
    doc.attr_count = next.attr_count;
    doc.block_count = next.block_count;
    doc.max_seen_depth = next.max_seen_depth;
    doc.error_pos = 0;
    return 0;
}
