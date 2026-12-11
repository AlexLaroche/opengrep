class Other {
  run(x) {
    // ok: factory-return-via-namespace-import
    sink(x);
  }
}
export function make() {
  return new Other();
}
