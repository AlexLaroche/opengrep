export function ping(address) {
  return new Promise(function (resolve) {
    function close() {
      resolve(address);
    }
    setTimeout(close, 1000);
  });
}
