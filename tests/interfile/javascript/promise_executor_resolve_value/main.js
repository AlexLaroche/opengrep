import { ping, refuse } from "./net";
export function go() {
  ping(source()).then((v) => {
    // ruleid: promise-executor-resolve-value
    sink(v);
  });
  refuse(source()).then((v) => {
    // ok: promise-executor-resolve-value
    sink(v);
  });
}
