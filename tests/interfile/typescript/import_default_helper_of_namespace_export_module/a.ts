function run(x) {
  // ruleid: import-default-helper-of-namespace-export-module
  sink(x);
}
namespace run {
  export const k = 1;
}
export = run;
