import { CodeGen } from "./codegen";

export function go() {
  const tainted = new CodeGen("a");
  tainted.push(source());
  // ruleid: prototype-object-methods-share-this
  sink(tainted.merge());
  const clean = new CodeGen("a");
  clean.push("constant");
  // ok: prototype-object-methods-share-this
  sink(clean.merge());
}

export function named() {
  const g = new CodeGen(source());
  // ruleid: prototype-object-methods-share-this
  sink(g.label());
  // ok: prototype-object-methods-share-this
  sink(g.merge());
}
