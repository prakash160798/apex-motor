# =========================================================
# Apex Motors — Production Dockerfile
# Static site served by Nginx (Alpine base for a small image)
# =========================================================

FROM nginx:alpine

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy our custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy the static website into nginx's web root
COPY website/ /usr/share/nginx/html/

# Document the port the container listens on
EXPOSE 80

# Basic container health check hitting the homepage
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
