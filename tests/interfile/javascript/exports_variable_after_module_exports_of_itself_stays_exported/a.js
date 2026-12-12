function run(x) {
  // ruleid: exports-variable-after-module-exports-of-itself-stays-exported
  sink(x);
}
function other(x) {
  // ok: exports-variable-after-module-exports-of-itself-stays-exported
  sink(x);
}
module.exports = exports;
exports.run = run;
