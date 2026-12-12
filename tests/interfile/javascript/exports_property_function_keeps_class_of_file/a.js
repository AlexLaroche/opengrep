class Helper {
  m(x) {
    // ruleid: exports-property-function-keeps-class-of-file
    sink(x);
  }
}
function make() {
  return new Helper();
}
exports.make = make;
exports.Helper = function () {};
