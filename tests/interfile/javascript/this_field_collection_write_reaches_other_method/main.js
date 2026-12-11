import { CodeGen } from "./codegen";
export function go() {
  const code = new CodeGen();
  code.push(source());
  // ruleid: this-field-collection-write-reaches-other-method
  sink(code.merge());
  // ok: this-field-collection-write-reaches-other-method
  sink(code.mergeOther());
}
