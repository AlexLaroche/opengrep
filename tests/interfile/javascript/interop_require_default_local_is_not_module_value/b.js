function go(x) {
  // ok: interop-require-default-local-is-not-module-value
  sink(x);
}
module.exports = go;
