exports.default = function (x) {
  // ruleid: exports-default-property-function-member
  sink(x);
};
exports.stay = function (x) {
  // ok: exports-default-property-function-member
  sink(x);
};
