function run(x) {
  // ruleid: module-exports-assigned-exports-variable-keeps-properties
  sink(x);
}
function other(x) {
  // ok: module-exports-assigned-exports-variable-keeps-properties
  sink(x);
}
exports.run = run;
module.exports = exports;
