class Helper {
  m(x) {
    // ok: exports-property-function-is-not-class-of-same-name
    sink(x);
  }
}
exports.Helper = function () {
  return {};
};
