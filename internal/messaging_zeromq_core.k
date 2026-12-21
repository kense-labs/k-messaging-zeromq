namespace messaging_zeromq_core;
import std;

inline fn fits_msg(cur_bytes: i64, add_bytes: i64, max_bytes: i64) -> bool {
    return add_bytes >= 0 && cur_bytes + add_bytes <= max_bytes;
}
