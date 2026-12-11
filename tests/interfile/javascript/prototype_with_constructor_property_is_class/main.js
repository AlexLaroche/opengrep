import { Buffer } from "./buffer";

export function go() {
  const tainted = new Buffer("a");
  tainted.add(source());
  // ruleid: prototype-with-constructor-property-is-class
  sink(tainted.text());
  const clean = new Buffer("a");
  clean.add("constant");
  // ok: prototype-with-constructor-property-is-class
  sink(clean.text());
}

export function named() {
  const g = new Buffer(source());
  // ruleid: prototype-with-constructor-property-is-class
  sink(g.label());
  // ok: prototype-with-constructor-property-is-class
  sink(g.text());
}
