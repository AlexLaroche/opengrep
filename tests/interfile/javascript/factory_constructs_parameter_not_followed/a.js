class Model {
  save(x) {
    // ok: factory-constructs-parameter-not-followed
    sink(x);
  }
}
export function build(Model) {
  return new Model();
}
