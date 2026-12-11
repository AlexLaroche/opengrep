export class Ops {
  run(name, v) {
    // ok: computed-this-method-does-not-call-itself
    sink(name);
    return this[name](v);
  }
  show(x) {
    // ruleid: computed-this-method-does-not-call-itself
    sink(x);
    return x;
  }
}

export class Batch {
  runAll(name, vs) {
    // ok: computed-this-method-does-not-call-itself
    sink(name);
    return vs.map((v) => this[name](v));
  }
  show(x) {
    // ruleid: computed-this-method-does-not-call-itself
    sink(x);
    return x;
  }
}
