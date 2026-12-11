class Svc {
  run(x: string) {
    // ruleid: factory-return-via-bare-import
    sink(x);
  }
}
export function getSvc() {
  return new Svc();
}
