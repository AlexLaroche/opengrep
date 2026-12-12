function run(x) {
  // ruleid: module-exports-object-renamed-member
  sink(x);
}
function keep(x) {
  // ok: module-exports-object-renamed-member
  sink(x);
}
module.exports = { go: run, stay: keep };
