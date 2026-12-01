FROM nginx:alpine

# Copy application files
COPY index.html /usr/share/nginx/html/index.html

# Expose HTTP port
EXPOSE 80

# Nginx runs in foreground
CMD ["nginx", "-g", "daemon off;"]

