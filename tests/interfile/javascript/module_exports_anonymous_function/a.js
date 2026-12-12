module.exports = function (x) {
  // ruleid: module-exports-anonymous-function
  sink(x);
};
const other = function (x) {
  // ok: module-exports-anonymous-function
  sink(x);
};
