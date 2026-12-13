export function ping(address, secret) {
  return new Promise(function (resolve) {
    function log(resolve) {
      resolve(secret);
    }
    log(console.log);
    resolve(address);
  });
}
