export function generate(pretty: string, doctype: string) {
  // ruleid: call-of-logical-or-resolves-operand
  sink(pretty);
  // ok: call-of-logical-or-resolves-operand
  sink(doctype);
}
