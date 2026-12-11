export function run(x: any) {
  // ok: local-alias-assigned-through-non-null-assertion-not-followed
  sink(x);
}
export function safe(x: any) {
  return x;
}
