function run(x) {
  // ruleid: exports-variable-reattached-to-module-exports
  sink(x);
}
function other(x) {
  // ok: exports-variable-reattached-to-module-exports
  sink(x);
}
module.exports = { other };
exports = module.exports;
exports.run = run;
