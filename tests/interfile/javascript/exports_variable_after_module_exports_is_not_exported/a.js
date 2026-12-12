function run(x) {
  // ruleid: exports-variable-after-module-exports-is-not-exported
  sink(x);
}
module.exports = { run };
exports.run = function (x) {
  // ok: exports-variable-after-module-exports-is-not-exported
  sink(x);
};
