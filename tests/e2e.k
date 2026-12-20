import std;
import messaging_zeromq from "..";

fn main() {
    // 01: 3-part multipart message (envelope + empty delimiter + body)
    var a = messaging_zeromq::new_assembler(3, 100);
    let r1 = messaging_zeromq::receive_message(a, 10, true);
    assert(r1.ok && !r1.complete && r1.msg_parts == 1);
    let r2 = messaging_zeromq::receive_message(a, 0, true);
    assert(r2.ok && !r2.complete && r2.msg_parts == 2);
    let r3 = messaging_zeromq::receive_message(a, 40, false);
    assert(r3.ok && r3.complete && r3.msg_parts == 3 && r3.msg_bytes == 50 && a.completed_msgs == 1);

    // 02: diagnostics for exceeding max_parts and max_bytes (resets state cleanly)
    assert(messaging_zeromq::receive_message(a, 10, true).ok);
    assert(messaging_zeromq::receive_message(a, 10, true).ok);
    assert(messaging_zeromq::receive_message(a, 10, true).ok);
    let e1 = messaging_zeromq::receive_message(a, 10, false);
    assert(!e1.ok && e1.rc == 2 && messaging_zeromq::zeromq_diagnostic(e1.rc) == "multipart_frame_limit_exceeded" && a.parts == 0);
    let e2 = messaging_zeromq::receive_message(a, 101, false);
    assert(!e2.ok && e2.rc == 3 && messaging_zeromq::zeromq_diagnostic(e2.rc) == "message_byte_limit_exceeded");

    // 03: next valid single-frame message succeeds cleanly after reset
    let r4 = messaging_zeromq::receive_message(a, 20, false);
    assert(r4.ok && r4.complete && r4.msg_parts == 1 && a.completed_msgs == 2);
    // diagnostic coverage
    assert(messaging_zeromq::zeromq_diagnostic(0) == "ok");
    assert(messaging_zeromq::zeromq_diagnostic(1) == "invalid_frame_length");
    assert(messaging_zeromq::zeromq_diagnostic(2) == "multipart_frame_limit_exceeded");
    assert(messaging_zeromq::zeromq_diagnostic(3) == "message_byte_limit_exceeded");
    assert(messaging_zeromq::zeromq_diagnostic(99) == "unknown_zeromq_error");
    assert(messaging_zeromq::zeromq_diagnostic(-1) == "unknown_zeromq_error");
    // edge coverage
    let e3 = messaging_zeromq::receive_message(a, -1, false);
    assert(!e3.ok && e3.rc == 1 && messaging_zeromq::zeromq_diagnostic(e3.rc) == "invalid_frame_length");
    print("E2E OK");
}
