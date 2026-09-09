# Contour — static site image
FROM nginx:1.27-alpine

# Remove nginx's default sample site
RUN rm -rf /usr/share/nginx/html/*

# Copy the static blog files into nginx's web root
COPY site/ /usr/share/nginx/html/

# Lightweight nginx config: clean caching for assets, SPA-less static serving
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
