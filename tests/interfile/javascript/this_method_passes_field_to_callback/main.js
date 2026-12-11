import { CodeGen } from "./codegen";
export function go() {
  const tainted = new CodeGen();
  tainted.source = [source()];
  // ruleid: this-method-passes-field-to-callback
  sink(tainted.merge());
  const clean = new CodeGen();
  clean.source = ["constant"];
  // ok: this-method-passes-field-to-callback
  sink(clean.merge());
}
