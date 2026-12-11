export class Compiler {
  compile(input) {
    // ruleid: new-property-of-parameter-constructs-unique-class
    sink(input);
  }
}

export class Other {
  compile(input) {
    // ok: new-property-of-parameter-constructs-unique-class
    sink(input);
  }
}

export function precompile(input, env) {
  return new env.Compiler().compile(input);
}

export class Runner {
  constructor(options) {
    this.options = options;
  }
  run() {
    // ruleid: new-property-of-parameter-constructs-unique-class
    sink(this.options);
  }
}

export function start(options, env) {
  return new env.Runner(options).run();
}
