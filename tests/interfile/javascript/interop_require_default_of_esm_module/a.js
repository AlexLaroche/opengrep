function run(x) {
  // ruleid: interop-require-default-of-esm-module
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-esm-module
  sink(x);
}
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = run;
exports.stay = keep;
