function run(x: string) {
  // ruleid: export-assignment-import-require
  sink(x);
}
function keep(x: string) {
  // ok: export-assignment-import-require
  sink(x);
}
export = run;
