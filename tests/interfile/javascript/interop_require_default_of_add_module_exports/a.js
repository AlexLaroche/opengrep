function run(x) {
  // ruleid: interop-require-default-of-add-module-exports
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-add-module-exports
  sink(x);
}
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = run;
exports.stay = keep;
module.exports = exports.default;
