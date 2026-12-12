function run(x) {
  // ruleid: module-exports-of-detached-exports-property
  sink(x);
}
exports.f = run;
module.exports = exports.f;
