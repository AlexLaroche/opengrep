class Helper {
  help() {}
}
module.exports = function (x) {
  // ok: module-exports-function-beside-class-method
  sink(x);
};
