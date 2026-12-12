function foo(x) {
  // ok: module-exports-default-property-keeps-module-value
  sink(x);
}
module.exports = foo;
