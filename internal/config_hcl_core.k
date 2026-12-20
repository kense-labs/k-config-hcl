namespace config_hcl_core;

import std;

fn is_space(b: u8) -> bool {
    return b == 32 || b == 9 || b == 10 || b == 13;
}

fn is_ident(b: u8) -> bool {
    return (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 95 || b == 45;
}

fn skip_ws(src: const u8[:], pos: i64&) {
    while pos < src.len {
        if is_space(src[pos]) {
            pos += 1;
        } else if src[pos] == 35 {
            while pos < src.len && src[pos] != 10 {
                pos += 1;
            }
        } else {
            break;
        }
    }
}

fn read_ident(src: const u8[:], pos: i64&) -> i64, i64 {
    let start = pos;
    while pos < src.len && is_ident(src[pos]) {
        pos += 1;
    }
    return start, pos;
}

fn read_quoted(src: const u8[:], pos: i64&) -> i64, i64, bool {
    if pos >= src.len || src[pos] != 34 {
        return 0, 0, false;
    }
    pos += 1;
    let start = pos;
    while pos < src.len && src[pos] != 34 {
        if src[pos] == 92 && pos + 1 < src.len {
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
