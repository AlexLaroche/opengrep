export function emit(x) {
  // ruleid: call-of-nested-logical-or-resolves-operand
  sink(x);
}

export function unused(x) {
  // ok: call-of-nested-logical-or-resolves-operand
  sink(x);
}
