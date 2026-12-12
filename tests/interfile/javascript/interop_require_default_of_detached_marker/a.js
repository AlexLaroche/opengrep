function run(x) {
  // ruleid: interop-require-default-of-detached-marker
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-detached-marker
  sink(x);
}
module.exports = run;
module.exports.stay = keep;
exports.__esModule = true;
