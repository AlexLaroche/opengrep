exports.run = function (x) {
  // ok: exports-property-reassigned-to-call-is-unbound
  sink(x);
};
exports.run = wrap(other);
