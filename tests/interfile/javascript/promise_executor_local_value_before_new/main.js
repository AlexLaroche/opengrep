import { ping } from "./net";
export function go() {
  ping(source()).then((v) => {
    // todoruleid: promise-executor-local-value-before-new
    sink(v);
  });
}
