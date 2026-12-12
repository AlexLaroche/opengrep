class Helper {
  run(x) {
    // ruleid: exports-property-class-keeps-class-of-file
    sink(x);
  }
}
class Other {
  run(x) {
    // ok: exports-property-class-keeps-class-of-file
    sink(x);
  }
}
function make() {
  return new Helper();
}
exports.make = make;
exports.Helper = Other;
