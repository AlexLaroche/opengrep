exports.run = function (x) {
  // ruleid: exports-property-function-expression
  sink(x);
};
const other = function (x) {
  // ok: exports-property-function-expression
  sink(x);
};
