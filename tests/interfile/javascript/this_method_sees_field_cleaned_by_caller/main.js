import { Holder } from "./holder";

export function cleaned() {
  const h = new Holder();
  h.x = source();
  // ok: this-method-sees-field-cleaned-by-caller
  sink(h.reset());
}

export function direct() {
  const h = new Holder();
  h.x = source();
  // ruleid: this-method-sees-field-cleaned-by-caller
  sink(h.read());
}
