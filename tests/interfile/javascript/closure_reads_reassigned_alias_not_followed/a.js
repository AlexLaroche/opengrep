export function run(x) {
  // ok: closure-reads-reassigned-alias-not-followed
  sink(x);
}
export function safe(x) {
  return x;
}
