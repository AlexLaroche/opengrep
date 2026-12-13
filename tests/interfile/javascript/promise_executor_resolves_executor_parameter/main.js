import { settle, settleWith } from "./net";
export function go() {
  settle("10.0.0.1", source()).then((v) => {
    // ok: promise-executor-resolves-executor-parameter
    sink(v);
  });
  settleWith("10.0.0.1", source()).then((v) => {
    // ruleid: promise-executor-resolves-executor-parameter
    sink(v);
  });
}
