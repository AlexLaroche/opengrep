function go(x) {
  // ok: exports-property-renamed-member-not-own-function
  sink(x);
}
function run(x) {
  // ruleid: exports-property-renamed-member-not-own-function
  sink(x);
}
exports.go = run;
