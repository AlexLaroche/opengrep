function run(x) {
  // ok: exports-assigned-with-module-exports-call-file-is-not-script
  sink(x);
}
exports = module.exports = mk();
