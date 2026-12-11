class Svc {
  run(x) {
    // ruleid: factory-return-via-namespace-import
    sink(x);
  }
}
export function getSvc() {
  return new Svc();
}
