function run(x) {
  // ruleid: interop-require-default-of-exports-object
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-exports-object
  sink(x);
}
exports.go = run;
exports.default = keep;
