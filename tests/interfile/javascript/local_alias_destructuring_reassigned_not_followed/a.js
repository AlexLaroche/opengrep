export function run(x) {
  // ok: local-alias-destructuring-reassigned-not-followed
  sink(x);
}
export function safe(x) {
  return x;
}
