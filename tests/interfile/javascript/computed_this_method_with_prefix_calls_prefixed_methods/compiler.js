export class Compiler {
  visitNode(node, value) {
    return this["visit" + node.type](node, value);
  }

  visitMixin(node, value) {
    // ruleid: computed-this-method-with-prefix-calls-prefixed-methods
    sink(value);
  }

  helper(node, value) {
    // ok: computed-this-method-with-prefix-calls-prefixed-methods
    sink(value);
  }
}
