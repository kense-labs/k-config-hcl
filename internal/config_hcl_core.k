namespace config_hcl_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn is_space(b: u8) -> bool {
    return b == 32 || b == 9 || b == 10 || b == 13;
}

inline fn is_ident(b: u8) -> bool {
    return (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 95 || b == 45;
}

inline fn skip_ws(src: const u8[:], pos: i64&) {
    while pos < src.len {
        if is_space(_k_at(src[..], pos)) {
            pos += 1;
        } else if _k_at(src[..], pos) == 35 {
            while pos >= 0 && pos < src.len && _k_at(src[..], pos) != 10 {
                pos += 1;
            }
        } else {
            break;
        }
    }
}

inline fn read_ident(src: const u8[:], pos: i64&) -> i64, i64 {
    let start = pos;
    while pos >= 0 && pos < src.len && is_ident(_k_at(src[..], pos)) {
        pos += 1;
    }
    return start, pos;
}

inline fn read_quoted(src: const u8[:], pos: i64&) -> i64, i64, bool {
    pos += 1;
    let start = pos;
    while pos >= 0 && pos < src.len && _k_at(src[..], pos) != 34 {
        if _k_at(src[..], pos) == 92 && pos + 1 < src.len {
            pos += 2;
        } else {
            pos += 1;
        }
    }
    if pos >= src.len {
        return 0, 0, false;
    }
    let end = pos;
    pos += 1;
    return start, end, true;
}
