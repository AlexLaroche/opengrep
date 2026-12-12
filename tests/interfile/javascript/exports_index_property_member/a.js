function run(x) {
  // ruleid: exports-index-property-member
  sink(x);
}
function keep(x) {
  // ok: exports-index-property-member
  sink(x);
}
exports["go"] = run;
exports["stay"] = keep;
