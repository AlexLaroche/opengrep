function held(x) {
  // todoruleid: module-exports-of-detached-exports-property
  sink(x);
}
function replaced(x) {
  // ok: module-exports-of-detached-exports-property
  sink(x);
}
exports.f = held;
module.exports = { f: replaced };
module.exports = exports.f;
