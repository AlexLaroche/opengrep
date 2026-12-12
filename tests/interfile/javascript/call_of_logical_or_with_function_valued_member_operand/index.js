export function go() {
  const o = {
    cb: function (x) {
      // ruleid: call-of-logical-or-with-function-valued-member-operand
      sink(x);
    },
  };
  (null || o.cb)(source());
}

export function control() {
  const p = {
    cb: function (x) {
      // ok: call-of-logical-or-with-function-valued-member-operand
      sink(x);
    },
  };
  (null || p.cb)("safe");
}
