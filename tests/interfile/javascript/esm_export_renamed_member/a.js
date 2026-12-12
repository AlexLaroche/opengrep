function run(x) {
  // ruleid: esm-export-renamed-member
  sink(x);
}
function keep(x) {
  // ok: esm-export-renamed-member
  sink(x);
}
export { run as go, keep as stay };
