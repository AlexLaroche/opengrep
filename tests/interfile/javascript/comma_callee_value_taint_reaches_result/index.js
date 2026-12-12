export function go() {
  const t = source();
  // ruleid: comma-callee-value-taint-reaches-result
  sink((0, t.m)());
}

export function control() {
  const u = "safe";
  // ok: comma-callee-value-taint-reaches-result
  sink((0, u.m)());
}
