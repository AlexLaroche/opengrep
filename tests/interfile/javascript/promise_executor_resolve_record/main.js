import { run } from "./net";
export function go() {
  run(source()).then((v) => {
    // ruleid: promise-executor-resolve-record
    sink(v.stdout);
  });
  run(source()).then((v) => {
    // todook: promise-executor-resolve-record
    sink(v.code);
  });
  run("ls").then((v) => {
    // ok: promise-executor-resolve-record
    sink(v.stdout);
  });
}
