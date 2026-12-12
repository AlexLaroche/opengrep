class Helper {
  run(x) {
    // ruleid: exports-property-class-keeps-return-class-of-file
    sink(x);
  }
}
class Other {
  run(x) {
    // ok: exports-property-class-keeps-return-class-of-file
    sink(x);
  }
}
class Box {
  make() {
    return new Helper();
  }
  use(x) {
    this.make().run(x);
  }
}
exports.Box = Box;
exports.Helper = Other;
