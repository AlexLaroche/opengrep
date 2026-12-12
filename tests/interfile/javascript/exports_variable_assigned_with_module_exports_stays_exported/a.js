function run(x) {
  // ruleid: exports-variable-assigned-with-module-exports-stays-exported
  sink(x);
}
function other(x) {
  // ok: exports-variable-assigned-with-module-exports-stays-exported
  sink(x);
}
module.exports = exports = { other };
exports.run = run;
