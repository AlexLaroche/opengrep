function run(x) {
  // ruleid: interop-require-default-of-esmodule-property
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-esmodule-property
  sink(x);
}
exports.__esModule = true;
exports.default = run;
exports.go = keep;
