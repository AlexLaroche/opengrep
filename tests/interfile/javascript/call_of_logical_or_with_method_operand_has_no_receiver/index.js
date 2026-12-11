import { Store } from "./store";

function keep(v) {}

export function go() {
  const s = new Store();
  (s.put || keep)(source());
  // ok: call-of-logical-or-with-method-operand-has-no-receiver
  sink(s.data);
}

export class Caller {
  run(alt) {
    const s = new Store();
    (alt || s.put)(source());
    // ok: call-of-logical-or-with-method-operand-has-no-receiver
    sink(this.data);
  }
}
