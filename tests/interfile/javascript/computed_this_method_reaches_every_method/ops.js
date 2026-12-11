export class ApplyOps {
  run(op) {
    this[op.name].apply(this, op.args);
  }
  literal(value) {
    // ruleid: computed-this-method-reaches-every-method
    sink(value);
  }
  constant(value) {
    // ok: computed-this-method-reaches-every-method
    sink("constant");
  }
}
export class IndexOps {
  dispatch(name, v) {
    this[name](v);
  }
  literal(value) {
    // ruleid: computed-this-method-reaches-every-method
    sink(value);
  }
}
export class CallOps {
  forward(name, v) {
    this[name].call(this, v);
  }
  literal(value) {
    // ruleid: computed-this-method-reaches-every-method
    sink(value);
  }
}
export class Other {
  literal(value) {
    // ok: computed-this-method-reaches-every-method
    sink(value);
  }
}
