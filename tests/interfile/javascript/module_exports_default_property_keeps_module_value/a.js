function foo(x) {
  // ruleid: module-exports-default-property-keeps-module-value
  sink(x);
}
module.exports = foo;
module.exports.default = wrap(foo);
