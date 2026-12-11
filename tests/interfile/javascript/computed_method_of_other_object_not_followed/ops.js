export class Ops {
  run(target, name, v) {
    target[name](v);
  }
  literal(value) {
    // ok: computed-method-of-other-object-not-followed
    sink(value);
  }
}
