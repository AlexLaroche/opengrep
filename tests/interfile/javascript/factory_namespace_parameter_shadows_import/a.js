class Svc {
  run(x) {
    // ok: factory-namespace-parameter-shadows-import
    sink(x);
  }
}
export function getSvc() {
  return new Svc();
}
