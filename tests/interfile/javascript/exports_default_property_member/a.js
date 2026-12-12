function run(x) {
  // ruleid: exports-default-property-member
  sink(x);
}
function keep(x) {
  // ok: exports-default-property-member
  sink(x);
}
exports.default = run;
exports.stay = keep;
