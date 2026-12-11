class Svc {
  run(x) {
    // ruleid: factory-return-class-of-callee-file
    sink(x);
  }
}
export function getSvc() {
  return new Svc();
}
