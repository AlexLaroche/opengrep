exports.start = function (x) {
  // ruleid: exports-variable-reassigned-is-not-exported
  sink(x);
};
exports = {};
exports.run = function (x) {
  // ok: exports-variable-reassigned-is-not-exported
  sink(x);
};
