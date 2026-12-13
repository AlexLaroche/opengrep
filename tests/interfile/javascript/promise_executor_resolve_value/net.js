export function ping(address) {
  return new Promise(function (resolve) {
    resolve(address);
  });
}
export function refuse(address) {
  return new Promise(function (resolve, reject) {
    reject(address);
  });
}
