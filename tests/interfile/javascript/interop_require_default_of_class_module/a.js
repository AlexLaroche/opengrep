class Runner {
  run(x) {
    // ruleid: interop-require-default-of-class-module
    sink(x);
  }
  keep(x) {
    // ok: interop-require-default-of-class-module
    sink(x);
  }
}
module.exports = Runner;
