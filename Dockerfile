# ---------- Stage 1: build the React app ----------
FROM node:22-alpine AS build
WORKDIR /app

# Only package.json (not the lock file): the lock created on Windows
# may lack the Linux build binaries, so npm resolves them here.
COPY package.json ./
RUN npm install

COPY . .
RUN npm run build

# ---------- Stage 2: serve dist with nginx ----------
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

# Cloud Run sends traffic to port 8080
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
