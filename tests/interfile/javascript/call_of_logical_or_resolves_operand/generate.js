module.exports = generate;
function generate(options) {
  // ruleid: call-of-logical-or-resolves-operand
  sink(options.pretty);
  // ok: call-of-logical-or-resolves-operand
  sink(options.doctype);
}
