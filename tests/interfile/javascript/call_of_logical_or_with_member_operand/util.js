export function emit(x) {
  // ruleid: call-of-logical-or-with-member-operand
  sink(x);
}

export function unused(x) {
  // ok: call-of-logical-or-with-member-operand
  sink(x);
}
