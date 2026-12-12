function run(x) {
  // ruleid: import-default-helper-of-commonjs-module
  sink(x);
}
function keep(x) {
  // ok: import-default-helper-of-commonjs-module
  sink(x);
}
module.exports = run;
module.exports.stay = keep;
