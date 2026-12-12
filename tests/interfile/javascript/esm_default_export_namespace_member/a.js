function run(x) {
  // ruleid: esm-default-export-namespace-member
  sink(x);
}
function keep(x) {
  // ok: esm-default-export-namespace-member
  sink(x);
}
export default run;
export { keep as stay };
