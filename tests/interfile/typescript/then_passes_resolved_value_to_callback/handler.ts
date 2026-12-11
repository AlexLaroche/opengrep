export function handle(v: string): number {
  // ruleid: then-passes-resolved-value-to-callback
  sink(v);
  return 0;
}
