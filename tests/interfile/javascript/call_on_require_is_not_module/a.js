function run(x) {
  // ok: call-on-require-is-not-module
  sink(x);
}
module.exports = run;
