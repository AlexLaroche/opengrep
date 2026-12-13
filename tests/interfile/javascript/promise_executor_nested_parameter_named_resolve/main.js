import { ping } from "./net";
export function go() {
  ping("10.0.0.1", source()).then((v) => {
    // ok: promise-executor-nested-parameter-named-resolve
    sink(v);
  });
  ping(source(), "s").then((v) => {
    // ruleid: promise-executor-nested-parameter-named-resolve
    sink(v);
  });
}
