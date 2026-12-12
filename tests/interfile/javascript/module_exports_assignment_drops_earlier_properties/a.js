exports.run = function (x) {
  // ok: module-exports-assignment-drops-earlier-properties
  sink(x);
};
function start(x) {
  // ruleid: module-exports-assignment-drops-earlier-properties
  sink(x);
}
module.exports = { start };
