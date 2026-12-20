import std;
import messaging_zeromq from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let lens = [-1, 0, 20, 60];
    for pre_parts in 3 {
        for li in 4 {
            for more_i in 2 {
                var a = messaging_zeromq::new_assembler(2, 50);
                a.parts = pre_parts;
                a.bytes = pre_parts * 10;
                let r = messaging_zeromq::receive_message(a, lens[li], more_i == 1);
                let exp = lens[li] >= 0 && (pre_parts + 1 <= 2) && (pre_parts * 10 + lens[li] <= 50);
                let post = if exp {
                    r.rc == 0 && r.complete == (more_i == 0) && r.msg_parts == pre_parts + 1
                } else {
                    r.rc != 0 && !r.complete
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
