FROM nginx:1.30.4-alpine

LABEL org.opencontainers.image.title="Shahriar Farhan Karim Portfolio" \
      org.opencontainers.image.description="Static portfolio website for the Jenkins and Docker CI lab"

RUN rm -rf /usr/share/nginx/html/*

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html styles.css script.js /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
