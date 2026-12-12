function run(x) {
  // ruleid: interop-require-default-of-commonjs-module
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-commonjs-module
  sink(x);
}
module.exports = run;
module.exports.stay = keep;
