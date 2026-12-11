import { handle } from "./handler";
export function go() {
  Promise.resolve(source()).then(handle);
  Promise.resolve(source()).then((v) => {
    // ruleid: then-passes-resolved-value-to-callback
    sink(v);
  });
}
