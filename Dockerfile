# Servidor de Kith (server/api) y landing (web/landing) para desplegar en laaabs-2. Guía: docs/despliegue.md.
FROM node:26-slim
WORKDIR /app
ENV NODE_ENV=production

# Dependencias del motor (Claude) y del cliente de Nova. La API no tiene dependencias.
COPY server/agents/package.json server/agents/package-lock.json server/agents/
COPY server/nova/package.json server/nova/package-lock.json server/nova/
RUN npm ci --prefix server/agents --omit=dev --no-audit --no-fund \
 && npm ci --prefix server/nova --omit=dev --no-audit --no-fund \
 && npm cache clean --force

COPY package.json ./
COPY shared ./shared
COPY server ./server
COPY web/landing ./web/landing

# Lo que cambia y hay que conservar vive en /datos (volumen): base de datos, estado del motor y sesión de Nova.
ENV PORT=8787 \
    KITH_DB=/datos/kith.db \
    KITH_ESTADO_DIR=/datos/estado \
    NOVA_AUTH_FILE=/datos/nova-auth.json
# Corre como root: así escribe en ./datos del servidor sin tocar permisos.
RUN mkdir -p /datos/estado
VOLUME /datos
EXPOSE 8787

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+process.env.PORT+'/api/salud').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "server/api/index.ts"]
