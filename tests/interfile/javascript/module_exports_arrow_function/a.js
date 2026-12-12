module.exports = (x) => {
  // ruleid: module-exports-arrow-function
  sink(x);
};
const other = function (x) {
  // ok: module-exports-arrow-function
  sink(x);
};
