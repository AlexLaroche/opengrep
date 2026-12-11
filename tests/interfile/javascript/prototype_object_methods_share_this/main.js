import { CodeGen } from "./codegen";

export function pushed() {
  const tainted = new CodeGen("a.js");
  tainted.push(source());
  // ruleid: prototype-object-methods-share-this
  sink(tainted.merge());
  const clean = new CodeGen("a.js");
  clean.push("constant");
  // ok: prototype-object-methods-share-this
  sink(clean.merge());
}

export function constructed() {
  const tainted = new CodeGen(source());
  // ruleid: prototype-object-methods-share-this
  sink(tainted.file());
  // ok: prototype-object-methods-share-this
  sink(tainted.merge());
}
