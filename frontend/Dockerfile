# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM node:16 as build
WORKDIR /build
COPY . .
RUN --mount=type=cache,target=main/node_modules \
    cd main && npm install && npm run build
RUN --mount=type=cache,target=image-tool/node_modules \
    cd image-tool && npm install && npm run build
RUN --mount=type=cache,target=pc-tool/node_modules \
    cd pc-tool && npm install && npm run build
RUN --mount=type=cache,target=text-tool/node_modules \
    cd text-tool && npm install && npm run build

FROM nginx:1.22

COPY --from=build /build/dist /usr/share/nginx/html

RUN cat > /etc/nginx/conf.d/default.conf <<'EOF'
server {
    listen 80;
    server_name _;

    root /usr/share/nginx/html/main;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /image-tool/ {
        alias /usr/share/nginx/html/image-tool/;
        index index.html;
    }

    location /pc-tool/ {
        alias /usr/share/nginx/html/pc-tool/;
        index index.html;
    }

    location /text-tool/ {
        alias /usr/share/nginx/html/text-tool/;
        index index.html;
    }
}
EOF
