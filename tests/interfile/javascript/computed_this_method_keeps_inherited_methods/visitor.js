class Base {
  visitId(v) {
    return v;
  }
}

export class Visitor extends Base {
  visitNum(v) {
    return 1;
  }

  tainted(k) {
    // ruleid: computed-this-method-keeps-inherited-methods
    sink(this["visit" + k](source()));
  }

  constant(k) {
    // ok: computed-this-method-keeps-inherited-methods
    sink(this["visit" + k]("constant"));
  }
}
