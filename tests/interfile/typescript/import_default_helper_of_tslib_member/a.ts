function run(x) {
  // ruleid: import-default-helper-of-tslib-member
  sink(x);
}
function keep(x) {
  // ok: import-default-helper-of-tslib-member
  sink(x);
}
module.exports = run;
module.exports.stay = keep;
