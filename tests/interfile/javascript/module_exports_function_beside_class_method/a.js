class Helper {
  help() {}
}
module.exports = function (x) {
  // ruleid: module-exports-function-beside-class-method
  sink(x);
};
