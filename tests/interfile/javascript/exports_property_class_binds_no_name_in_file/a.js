class Kind {
  run(x) {
    // ok: exports-property-class-binds-no-name-in-file
    sink(x);
  }
}
function make(x) {
  // ruleid: exports-property-class-binds-no-name-in-file
  sink(x);
  return new Shape();
}
exports.make = make;
exports.Shape = Kind;
