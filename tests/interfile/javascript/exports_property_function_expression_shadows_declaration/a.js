function run(x) {
  // ok: exports-property-function-expression-shadows-declaration
  sink(x);
}
exports.run = function (x) {
  // ruleid: exports-property-function-expression-shadows-declaration
  sink(x);
};
