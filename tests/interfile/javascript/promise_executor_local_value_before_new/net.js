export function ping(address) {
  const target = "-c 1 " + address;
  return new Promise(function (resolve) {
    resolve(target);
  });
}
