function run(x) {
  // ok: exports-default-property-name-is-not-module-value
  sink(x);
}
function keep(x) {
  // ruleid: exports-default-property-name-is-not-module-value
  sink(x);
}
exports.default = run;
exports.keep = keep;
