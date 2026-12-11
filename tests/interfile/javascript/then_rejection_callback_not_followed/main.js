export function go() {
  Promise.resolve(source()).then(
    (v) => {
      // ruleid: then-rejection-callback-not-followed
      sink(v);
    },
    (e) => {
      // ok: then-rejection-callback-not-followed
      sink(e);
    }
  );
}
