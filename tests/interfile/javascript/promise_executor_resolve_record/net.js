export function run(command) {
  return new Promise(function (resolve) {
    resolve({ stdout: command, code: 0 });
  });
}
