exports.run = function (x: string) {
  // ruleid: ts-exports-property-function-expression
  sink(x);
};
const other = function (x: string) {
  // ok: ts-exports-property-function-expression
  sink(x);
};
