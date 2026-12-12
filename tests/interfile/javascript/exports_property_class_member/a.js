class Kind {
  run(x) {
    // ruleid: exports-property-class-member
    sink(x);
  }
}
class Kept {
  run(x) {
    // ok: exports-property-class-member
    sink(x);
  }
}
exports.Shape = Kind;
exports.Stay = Kept;
