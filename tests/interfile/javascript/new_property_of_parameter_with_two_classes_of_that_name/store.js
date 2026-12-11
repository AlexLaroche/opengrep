export class Store {
  save(value) {
    // ok: new-property-of-parameter-with-two-classes-of-that-name
    sink(value);
  }
}

export function persist(value, env) {
  return new env.Store().save(value);
}
