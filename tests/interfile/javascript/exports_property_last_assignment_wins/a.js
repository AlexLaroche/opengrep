exports.run = function (x) {
  // ok: exports-property-last-assignment-wins
  sink(x);
};
exports.run = function (x) {
  // ruleid: exports-property-last-assignment-wins
  sink(x);
};
