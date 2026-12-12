function run(x) {
  // ruleid: interop-require-default-of-reexporting-module
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-reexporting-module
  sink(x);
}
export { run, keep };
