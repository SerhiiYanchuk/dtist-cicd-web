FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="dtist-cicd-web" \
      org.opencontainers.image.description="Development Trends in Information Systems and Technologies, lab 1: CI/CD demo site"

# Replace the default nginx page with our app
RUN rm -rf /usr/share/nginx/html/*
COPY app/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s CMD ["wget", "-q", "-O", "/dev/null", "http://localhost/"]
