function run(x) {
  // ruleid: comma-callee-calls-last-operand
  sink(x);
}
function hidden(x) {
  // ok: comma-callee-calls-last-operand
  sink(x);
}
module.exports = { run, hidden };
