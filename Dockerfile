
# Use lightweight Nginx image
FROM nginx:alpine

# Copy application files to Nginx web directory
COPY app/ /usr/share/nginx/html/

# Expose HTTP port
EXPOSE 80
