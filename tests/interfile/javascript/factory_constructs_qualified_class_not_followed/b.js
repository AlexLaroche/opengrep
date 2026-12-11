import * as m from "./m";
class Foo {
  run(x) {
    // ok: factory-constructs-qualified-class-not-followed
    sink(x);
  }
}
export function make() {
  return new m.Foo();
}
