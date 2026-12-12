function helper(x) {
  // ok: exports-property-reassigned-file-is-not-script
  sink(x);
}
function f() {}
exports.f = f;
exports.f = wrap(f);
