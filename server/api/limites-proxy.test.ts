// La IP del cliente detrás del nginx de Docker (red privada 172.x).
import { test } from "node:test";
import assert from "node:assert/strict";
import { ipDe } from "./limites.ts";

const cab = { "cf-connecting-ip": "203.0.113.7" };

test("sin la variable, una conexión desde la red de Docker no se fía de las cabeceras", () => {
  delete process.env.KITH_PROXY_RED_PRIVADA;
  assert.equal(ipDe("172.18.0.3", cab), "172.18.0.3");
  assert.equal(ipDe("127.0.0.1", cab), "203.0.113.7");
});

test("con KITH_PROXY_RED_PRIVADA=1 se fía del nginx en 172.16/12, 10/8 y 192.168/16, y no de una IP pública", () => {
  process.env.KITH_PROXY_RED_PRIVADA = "1";
  try {
    assert.equal(ipDe("172.18.0.3", cab), "203.0.113.7");
    assert.equal(ipDe("::ffff:172.18.0.3", cab), "203.0.113.7");
    assert.equal(ipDe("10.0.0.5", cab), "203.0.113.7");
    assert.equal(ipDe("192.168.1.9", cab), "203.0.113.7");
    assert.equal(ipDe("172.32.0.1", cab), "172.32.0.1");
    assert.equal(ipDe("8.8.8.8", cab), "8.8.8.8");
  } finally { delete process.env.KITH_PROXY_RED_PRIVADA; }
});
