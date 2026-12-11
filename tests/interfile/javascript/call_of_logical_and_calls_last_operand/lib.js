export function check(x) {
  // ok: call-of-logical-and-calls-last-operand
  sink(x);
  return true;
}

export function run(x) {
  // ruleid: call-of-logical-and-calls-last-operand
  sink(x);
}

export function constant(x) {
  return "constant";
}
