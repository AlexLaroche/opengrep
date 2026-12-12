function run(x) {
  // ruleid: exports-property-renamed-member
  sink(x);
}
function keep(x) {
  // ok: exports-property-renamed-member
  sink(x);
}
exports.go = run;
exports.stay = keep;
