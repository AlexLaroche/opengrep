function run(x) {
  // ruleid: interop-require-wildcard-member
  sink(x);
}
function keep(x) {
  // ok: interop-require-wildcard-member
  sink(x);
}
exports.go = run;
exports.stay = keep;
