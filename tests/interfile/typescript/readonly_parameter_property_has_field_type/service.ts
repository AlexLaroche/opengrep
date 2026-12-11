export class Service {
  run(x: string) {
    // ruleid: readonly-parameter-property-has-field-type
    sink(x);
  }
}

export class Other {
  run(x: string) {
    // ok: readonly-parameter-property-has-field-type
    sink(x);
  }
}
