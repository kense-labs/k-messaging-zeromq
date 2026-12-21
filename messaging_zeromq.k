namespace messaging_zeromq;
import std;
import .internal.messaging_zeromq_core;

struct ZmqAssembler {
    max_parts:      i64 = 4,
    max_bytes:      i64 = 1024,
    parts:          i64 = 0,
    bytes:          i64 = 0,
    completed_msgs: i64 = 0,
}

struct RecvResult {
    ok:        bool = false,
    rc:        i64  = 0,
    complete:  bool = false,
    msg_parts: i64  = 0,
    msg_bytes: i64  = 0,
}

inline fn new_assembler(max_parts: i64, max_bytes: i64) -> ZmqAssembler {
    var mp = if max_parts < 1 { 1 } else { max_parts };
    var mb = if max_bytes < 1 { 1 } else { max_bytes };
    return ZmqAssembler { max_parts: mp, max_bytes: mb, .. };
}

inline fn zeromq_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_frame_length"; }
    if rc == 2 { return "multipart_frame_limit_exceeded"; }
    if rc == 3 { return "message_byte_limit_exceeded"; }
    return "unknown_zeromq_error";
}

inline fn receive_message(st: ZmqAssembler&, frame_bytes: i64, more: bool) -> RecvResult {
    if frame_bytes < 0 {
        return RecvResult { ok: false, rc: 1, .. };
    }
    if st.parts + 1 > st.max_parts {
        // Drop poisoned partial message cleanly
        st.parts = 0;
        st.bytes = 0;
        return RecvResult { ok: false, rc: 2, .. };
    }
    if !messaging_zeromq_core::fits_msg(st.bytes, frame_bytes, st.max_bytes) {
        st.parts = 0;
        st.bytes = 0;
        return RecvResult { ok: false, rc: 3, .. };
    }
    st.parts += 1;
    st.bytes += frame_bytes;
    if !more {
        let p = st.parts;
        let b = st.bytes;
        st.parts = 0;
        st.bytes = 0;
        st.completed_msgs += 1;
        return RecvResult { ok: true, rc: 0, complete: true, msg_parts: p, msg_bytes: b };
    }
    return RecvResult { ok: true, rc: 0, complete: false, msg_parts: st.parts, msg_bytes: st.bytes };
}
