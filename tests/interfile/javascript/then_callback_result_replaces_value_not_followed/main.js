export async function go() {
  const n = await Promise.resolve(source()).then((v) => 0);
  // ok: then-callback-result-replaces-value-not-followed
  sink(n);
  Promise.resolve(source()).then((v) => 0).then((w) => {
    // ok: then-callback-result-replaces-value-not-followed
    sink(w);
  });
}
