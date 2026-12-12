function run(x) {
  // ruleid: interop-require-default-prefers-module-value
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-prefers-module-value
  sink(x);
}
module.exports = run;
module.exports.default = keep;
