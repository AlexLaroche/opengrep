export function go(p) {
  p.then(() => source()).then((v) => {
    // ruleid: then-returns-callback-result
    sink(v);
  });
}
