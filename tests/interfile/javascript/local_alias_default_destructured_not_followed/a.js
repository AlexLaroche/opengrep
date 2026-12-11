export function run(x) {
  // ok: local-alias-default-destructured-not-followed
  sink(x);
}
export function safe(x) {
  return x;
}
