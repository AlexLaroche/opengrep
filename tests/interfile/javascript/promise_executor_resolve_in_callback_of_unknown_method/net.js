import net from "net";
export function ping(address) {
  return new Promise(function (resolve) {
    const socket = new net.Socket();
    socket.connect(80, address, close);
    function close() {
      socket.destroy();
      resolve(address);
    }
  });
}
