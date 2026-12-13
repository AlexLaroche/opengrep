import { ping } from "./net";
export function go() {
  ping(source()).then((v) => {
    // ruleid: promise-executor-resolve-in-callback-of-unknown-method
    sink(v);
  });
  ping("10.0.0.1").then((v) => {
    // ok: promise-executor-resolve-in-callback-of-unknown-method
    sink(v);
  });
}
