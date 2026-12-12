export function go() {
  const o = {
    cb: function (x) {
      // ruleid: comma-callee-function-valued-member
      sink(x);
    },
  };
  (0, o.cb)(source());
}

export function control() {
  const p = {
    cb: function (x) {
      // ok: comma-callee-function-valued-member
      sink(x);
    },
  };
  (0, p.cb)("safe");
}
