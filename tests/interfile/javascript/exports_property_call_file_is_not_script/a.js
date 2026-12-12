function helper(x) {
  // ok: exports-property-call-file-is-not-script
  sink(x);
}
exports.f = wrap(helper);
