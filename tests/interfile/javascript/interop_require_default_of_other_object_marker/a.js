function run(x) {
  // ruleid: interop-require-default-of-other-object-marker
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-other-object-marker
  sink(x);
}
module.exports = run;
module.exports.default = keep;
var other = {};
Object.defineProperty(other, "__esModule", { value: true });
