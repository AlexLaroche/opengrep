export function viaComma() {
  const o = { m: function (f) { this.data = source(); } };
  const cb = function () {};
  (0, o.m)(cb);
  // ok: comma-callee-with-function-argument-has-no-receiver
  sink(o.data);
}

export function viaDirect() {
  const o = { m: function (f) { this.data = source(); } };
  const cb = function () {};
  o.m(cb);
  // ruleid: comma-callee-with-function-argument-has-no-receiver
  sink(o.data);
}
