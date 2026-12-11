import { Printer } from "./printer";

export function go() {
  const tainted = new Printer();
  tainted.emit(source());
  // ruleid: prototype-member-assignment-is-method
  sink(tainted.text());
  const clean = new Printer();
  clean.emit("constant");
  // ok: prototype-member-assignment-is-method
  sink(clean.text());
}
