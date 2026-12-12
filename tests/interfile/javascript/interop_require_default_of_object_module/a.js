function run(x) {
  // ruleid: interop-require-default-of-object-module
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-object-module
  sink(x);
}
module.exports = { run: run, default: keep };
