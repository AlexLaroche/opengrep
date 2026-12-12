function run(x) {
  // ruleid: interop-require-default-of-es-module-source
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-es-module-source
  sink(x);
}
export default run;
export { keep };
