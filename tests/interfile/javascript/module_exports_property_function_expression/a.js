module.exports.run = function (x) {
  // ruleid: module-exports-property-function-expression
  sink(x);
};
const other = function (x) {
  // ok: module-exports-property-function-expression
  sink(x);
};
