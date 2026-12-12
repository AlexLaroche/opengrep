function replaced(x) {
  // ok: module-exports-assigned-with-exports-replaces-properties
  sink(x);
}
function assigned(x) {
  // ruleid: module-exports-assigned-with-exports-replaces-properties
  sink(x);
}
exports.f = replaced;
module.exports = exports = { f: assigned };
