function run(x) {
  // ruleid: module-exports-of-default-property
  sink(x);
}
function keep(x) {
  // ok: module-exports-of-default-property
  sink(x);
}
exports.default = run;
exports.stay = keep;
module.exports = exports.default;
