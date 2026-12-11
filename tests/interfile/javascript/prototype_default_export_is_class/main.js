import CodeGen from "./codegen";

export function go() {
  const tainted = new CodeGen("a");
  tainted.push(source());
  // ruleid: prototype-default-export-is-class
  sink(tainted.merge());
  const clean = new CodeGen("a");
  clean.push("constant");
  // ok: prototype-default-export-is-class
  sink(clean.merge());
}

export function named() {
  const g = new CodeGen(source());
  // ruleid: prototype-default-export-is-class
  sink(g.label());
  // ok: prototype-default-export-is-class
  sink(g.merge());
}
