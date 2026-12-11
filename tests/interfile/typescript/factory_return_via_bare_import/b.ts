class Other {
  run(x: string) {
    // ok: factory-return-via-bare-import
    sink(x);
  }
}
export function make() {
  return new Other();
}
