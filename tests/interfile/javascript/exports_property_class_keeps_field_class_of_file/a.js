class Helper {
  run(x) {
    // ruleid: exports-property-class-keeps-field-class-of-file
    sink(x);
  }
}
class Other {
  run(x) {
    // ok: exports-property-class-keeps-field-class-of-file
    sink(x);
  }
}
class Box {
  constructor() {
    this.h = new Helper();
  }
  use(x) {
    this.h.run(x);
  }
}
exports.Box = Box;
exports.Helper = Other;
