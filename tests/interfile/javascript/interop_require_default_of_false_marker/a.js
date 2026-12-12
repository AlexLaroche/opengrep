function run(x) {
  // ruleid: interop-require-default-of-false-marker
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-false-marker
  sink(x);
}
exports.__esModule = false;
exports.default = keep;
exports.go = run;
