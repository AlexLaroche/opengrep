import { run, runAndResolve } from "./net";
export function go() {
  run(console.log, source()).then((v) => {
    // ok: promise-executor-captured-callback-is-not-resolve
    sink(v);
  });
  runAndResolve(console.log, source()).then((v) => {
    // ruleid: promise-executor-captured-callback-is-not-resolve
    sink(v);
  });
}
