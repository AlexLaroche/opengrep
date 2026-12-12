export class Store {
  put(v) {
    // ruleid: comma-callee-member-has-no-receiver
    sink(v);
    this.data = v;
  }

  set(v) {
    this.data = v;
  }
}
