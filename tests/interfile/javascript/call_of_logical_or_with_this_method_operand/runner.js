export class Runner {
  run(alt) {
    (alt || this.write)(source());
  }

  write(x) {
    // ruleid: call-of-logical-or-with-this-method-operand
    sink(x);
  }

  other(x) {
    // ok: call-of-logical-or-with-this-method-operand
    sink(x);
  }
}
