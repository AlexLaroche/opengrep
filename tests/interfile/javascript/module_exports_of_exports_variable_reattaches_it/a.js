function start(x) {
  // ok: module-exports-of-exports-variable-reattaches-it
  sink(x);
}
function run(x) {
  // ruleid: module-exports-of-exports-variable-reattaches-it
  sink(x);
}
module.exports = { start };
module.exports = exports;
exports.run = run;
