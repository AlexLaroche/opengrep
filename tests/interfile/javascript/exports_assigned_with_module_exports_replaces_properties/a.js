function replaced(x) {
  // ok: exports-assigned-with-module-exports-replaces-properties
  sink(x);
}
function assigned(x) {
  // ruleid: exports-assigned-with-module-exports-replaces-properties
  sink(x);
}
exports.f = replaced;
exports = module.exports = { f: assigned };
