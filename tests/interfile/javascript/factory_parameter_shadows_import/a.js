class Svc {
  run(x) {
    // ok: factory-parameter-shadows-import
    sink(x);
  }
}
export function make() {
  return new Svc();
}
