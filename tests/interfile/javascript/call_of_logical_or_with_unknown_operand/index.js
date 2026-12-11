function constant(x) {
  return "constant";
}

function empty(x) {
  return "";
}

export function unknown(alt) {
  // ruleid: call-of-logical-or-with-unknown-operand
  sink((alt || constant)(source()));
}

export function known() {
  // ok: call-of-logical-or-with-unknown-operand
  sink((constant || empty)(source()));
}
