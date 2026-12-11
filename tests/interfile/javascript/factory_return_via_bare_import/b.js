class Other {
  run(x) {
    // ok: factory-return-via-bare-import
    sink(x);
  }
}
export function make() {
  return new Other();
}
