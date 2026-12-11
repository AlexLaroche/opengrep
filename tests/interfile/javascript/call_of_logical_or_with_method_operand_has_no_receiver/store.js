export class Store {
  put(v) {
    // ruleid: call-of-logical-or-with-method-operand-has-no-receiver
    sink(v);
    this.data = v;
  }
}
