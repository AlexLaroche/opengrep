function run(x) {
  // ruleid: interop-require-default-of-false-define-property
  sink(x);
}
function keep(x) {
  // ok: interop-require-default-of-false-define-property
  sink(x);
}
Object.defineProperty(exports, "__esModule", { value: false });
exports.default = keep;
exports.go = run;
