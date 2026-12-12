function helper(x) {
  // ok: module-exports-call-file-is-not-script
  sink(x);
}
module.exports = wrap(helper);
