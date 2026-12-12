import { Store } from "./store";

export function go() {
  const s = new Store();
  (0, s.put)(source());
  // ok: comma-callee-member-has-no-receiver
  sink(s.data);
}

export function control() {
  const s = new Store();
  s.set(source());
  // ruleid: comma-callee-member-has-no-receiver
  sink(s.data);
}
