export function ping(address) {
  const pinged = new Promise(function (resolve) {
    resolve(address);
  });
  return pinged;
}
