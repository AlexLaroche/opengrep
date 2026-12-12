function run(x) {
  // ruleid: comma-callee-at-top-level
  sink(x);
}
function hidden(x) {
  // ok: comma-callee-at-top-level
  sink(x);
}
module.exports = { run, hidden };
