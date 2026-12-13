import { ping } from "./net";
export function go() {
  ping(source()).then((v) => {
    // ruleid: promise-executor-resolve-in-nested-callback-of-callback
    sink(v);
  });
  ping("10.0.0.1").then((v) => {
    // ok: promise-executor-resolve-in-nested-callback-of-callback
    sink(v);
  });
}
