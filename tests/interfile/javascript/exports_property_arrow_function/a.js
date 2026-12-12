exports.run = (x) => {
  // ruleid: exports-property-arrow-function
  sink(x);
};
const other = (x) => {
  // ok: exports-property-arrow-function
  sink(x);
};
