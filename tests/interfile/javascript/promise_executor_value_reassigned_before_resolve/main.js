import { ping, pingAsGiven } from "./net";
export function go() {
  ping(source()).then((v) => {
    // ok: promise-executor-value-reassigned-before-resolve
    sink(v);
  });
  pingAsGiven(source()).then((v) => {
    // ruleid: promise-executor-value-reassigned-before-resolve
    sink(v);
  });
}
