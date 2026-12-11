module.exports = generate;
function generate(options) {
  // ruleid: call-of-nullish-coalescing-calls-each-operand
  sink(options.pretty);
  // ok: call-of-nullish-coalescing-calls-each-operand
  sink(options.doctype);
}
