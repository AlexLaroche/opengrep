export class Svc {
  run(x) {
    // ok: factory-return-of-nested-function
    sink(x);
  }
}
