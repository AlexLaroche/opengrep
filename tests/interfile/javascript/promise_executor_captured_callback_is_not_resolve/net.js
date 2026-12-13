export function run(task, secret) {
  return new Promise(function (resolve) {
    task(secret);
    resolve("done");
  });
}
export function runAndResolve(task, secret) {
  return new Promise(function (resolve) {
    task(secret);
    resolve(secret);
  });
}
