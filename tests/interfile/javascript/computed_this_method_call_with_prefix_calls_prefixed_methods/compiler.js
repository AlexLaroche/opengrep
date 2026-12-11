export class Compiler {
  visitNode(node, value) {
    return this["visit" + node.type].call(this, node, value);
  }

  visitMixin(node, value) {
    // ruleid: computed-this-method-call-with-prefix-calls-prefixed-methods
    sink(value);
  }

  helper(node, value) {
    // ok: computed-this-method-call-with-prefix-calls-prefixed-methods
    sink(value);
  }
}
