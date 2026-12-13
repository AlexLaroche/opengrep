import { ping } from "./net";
export function go() {
  ping(source()).then((v) => {
    // todook: promise-executor-nested-assignment-not-seen
    sink(v);
  });
}
