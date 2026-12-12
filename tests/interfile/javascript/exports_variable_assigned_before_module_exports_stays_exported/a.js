function run(x) {
  // ruleid: exports-variable-assigned-before-module-exports-stays-exported
  sink(x);
}
function other(x) {
  // ok: exports-variable-assigned-before-module-exports-stays-exported
  sink(x);
}
exports = module.exports = { other };
exports.run = run;
