import { check, run, constant } from "./lib";

export function go() {
  (check && run)(source());
}

export function value() {
  // ok: call-of-logical-and-calls-last-operand
  sink((check && constant)(source()));
}
