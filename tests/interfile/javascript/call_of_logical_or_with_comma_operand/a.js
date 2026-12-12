function run(x) {
  // ruleid: call-of-logical-or-with-comma-operand
  sink(x);
}
function hidden(x) {
  // ok: call-of-logical-or-with-comma-operand
  sink(x);
}
module.exports = { run, hidden };
