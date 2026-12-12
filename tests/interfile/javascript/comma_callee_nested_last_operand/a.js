function run(x) {
  // ruleid: comma-callee-nested-last-operand
  sink(x);
}
function hidden(x) {
  // ok: comma-callee-nested-last-operand
  sink(x);
}
module.exports = { run, hidden };
